delimiter ;
drop procedure if exists avaluo30.cat_calcula_exencion_factor_dfl2_500;
drop procedure if exists avaluo30.cat_calcula_exencion_factor_dfl2_500_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_factor_dfl2_500_pais(
    p_id_catastro int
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

        call avaluo30.cat_calcula_exencion_factor_dfl2_500(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_factor_dfl2_500(
    p_id_catastro int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    declare l_id_param_exencion int;

    select pc.id
      into l_id_param_exencion
      from av30_catastro.catastro c
      join av30_proceso.param_compuesto pc
            on pc.eac = c.eac
           and pc.nombre = 'exencion'
           and pc.activo = 1
     where c.id = p_id_catastro;

    if l_id_param_exencion is null then
        signal sqlstate '45001' 
           set message_text = 'no se ha definido param_compuesto ''exencion'' para EAC';
    end if;
    
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_factor_dfl2_500') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_factor_dfl2_500');

    insert into av30_catastro_ext.predio_exencion_factor_dfl2_500 (
           id_catastro,
           rol,
           factor
    )
    select distinct -- por si algun predio tiene 2 exenciones DFL/2
           c.id,
           p.rol,
           (coalesce(p.avaluo_construccion, 0) + coalesce(p.avaluo_terreno, 0) * 500 / p.superficie) / p.avaluo 
      from av30_catastro.catastro c
      join av30_proceso.eac eac
            on eac.eac = c.eac
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna 
      join av30_catastro_ext.predio_avaluo_exento_recalc per
            on per.id_catastro = c.id
           and per.rol = p.rol
      join av30_catastro.predio_exencion pe
            on pe.id_catastro = c.id
           and pe.rol = p.rol
      -- join av30_general.exencion ex
      join av30_param_predio.exencion ex
            on ex.id_param = l_id_param_exencion
           and ex.tipo = 'P' 
           and ex.codigo = pe.cod_exencion
           -- descarta exenciones vencidas
           and eac.ano <= coalesce(pe.ano_exencion, 3000)
           -- exenciones dfl2
           and ex.exencion_dfl2 = 1
     where c.id = p_id_catastro
       and p.superficie_agregada > 500
       and p.superficie > 0
       and p.avaluo > 0;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_factor_dfl2_500');   
end;
//

delimiter ;
