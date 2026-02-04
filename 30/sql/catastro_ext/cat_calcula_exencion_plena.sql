delimiter ;
drop procedure if exists avaluo30.cat_calcula_exencion_plena;
drop procedure if exists avaluo30.cat_calcula_exencion_plena_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_plena_pais(
    p_id_catastro int,
    p_id_param_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_calcula_exencion_plena(p_id_catastro, p_id_param_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

-- TODO: calculo de exencion plena puede pasar a ser un join en calculo avaluo exento,
--       como en version Oracle
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_plena(
    p_id_catastro int,
    p_id_param_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_plena') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_plena');

    insert into av30_catastro_ext.predio_exencion_plena(
           id_catastro,
           rol,
           avaluo,
           avaluo_exento)
    select c.id,
           p.rol,
           p.avaluo,
           p.avaluo
      from av30_catastro.catastro c
      join av30_proceso.eac eac
            on eac.eac = c.eac
      left join av30_proceso.param_proceso pp
            on pp.id = p_id_param_proceso
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
      join av30_catastro_ext.predio_avaluo_exento_recalc per
            on per.id_catastro = c.id
           and per.rol = p.rol
      left join av30_general.cambio_moneda inf -- inflacion exencion plenos derechos
            on inf.moneda1 = pp.moneda_exencion_plenos_derechos
           and inf.moneda2 = eac.moneda
      left join av30_general.cambio_moneda def -- deflacion exencion plenos derechos
            on def.moneda1 = eac.moneda
           and def.moneda2 = pp.moneda_exencion_plenos_derechos
     where c.id = p_id_catastro
       and p.avaluo <= pp.exencion_plenos_derechos * coalesce(inf.factor_actualizacion, 1) 
                     / coalesce(def.factor_actualizacion, 1);

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_plena');   
end;
//

delimiter ;
