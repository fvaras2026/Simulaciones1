use avaluo30;

delimiter ;
drop procedure if exists cat_calcula_cuota_sag;
drop procedure if exists cat_calcula_cuota_sag_base;
drop procedure if exists cat_calcula_cuota_sag_pais;

delimiter //
create 
-- definer = jnavarro 
procedure cat_calcula_cuota_sag_pais(
    p_id_catastro int,
    p_moneda decimal(5,0) -- TODO: este parametro debe desaparece, la cuota SAG se calcula en moneda EAC
                          --       tambien debe eliminarse la tabla av30_catastro.catastro_cuota_sag,
                          --       y proc cat_calcula_cuota_sag_base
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

    if tarea_cerrada(p_id_catastro, '0', 'cat_calcula_cuota_sag_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_pais');

    call cat_calcula_cuota_sag_base(p_id_catastro, p_moneda);

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_calcula_cuota_sag(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_calcula_cuota_sag_base(
    p_id_catastro int,
    p_moneda decimal(5,0)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_catastro, '0', 'cat_calcula_cuota_sag_base') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_base');

    -- el calculo que se esta realizando pasa a ser el activo,
    -- los anteriores, si hubiera, quedan inactivos
    update av30_catastro.catastro_cuota_sag
       set activo = 0
     where id_catastro = p_id_catastro;

    insert into av30_catastro.catastro_cuota_sag (
           id_catastro,
           fecha_creacion,
           moneda,
           activo)
    values(p_id_catastro,
           sysdate(),
           p_moneda,
           1);

    call cierra_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_base');
end;
//

create 
-- definer = jnavarro 
procedure cat_calcula_cuota_sag(
    p_id_catastro int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_cuota_sag') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_cuota_sag');

    insert into av30_catastro.cuota_sag (
           id_catastro_cuota_sag,
           rol,
           avaluo_terreno,
           avaluo_construccion,
           avaluo,
           avaluo_exento,
           cuota_sin_alza_gradual)
    select a.id_catastro_cuota_sag,
           a.rol,
           a.avaluo_terreno,
           a.avaluo_construccion,
           a.avaluo,
           a.avaluo_exento,
           case when a.tipo in ('RI', 'RP') 
               then round((
                        t.tasa1 *
                        greatest(0,
                                 least(a.avaluo, coalesce(t.avaluo2, a.avaluo))
                                 - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
                        + 
                        coalesce(t.tasa2, 0) *
                        greatest(0,
                                 a.avaluo
                                 - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo2, a.avaluo)))
                        )
                        * 0.01 -- tasas son porcentajes (en calculo SAG en simulacion, 
                               -- hay un round luego de esto)
                        * 0.5)
               else 0
           end 
      from (
    select c.id as id_catastro_cuota_sag,
           p.rol,
           p.tipo,
           p.eac_base,
           p.cod_comuna,
           p.cod_destino,
           round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_terreno)      as avaluo_terreno,
           round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_construccion) as avaluo_construccion,
           round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo)              as avaluo,
           round(coalesce(case when p.moneda_avaluo_exento_dw = c.moneda 
                               then 1.0 
                               else ipc_av_ex_vigente.factor_actualizacion end, 
                          ipc.factor_actualizacion, 1) * p.avaluo_exento_dw) as avaluo_exento
      from av30_catastro.catastro_cuota_sag c
      join av30_catastro.predio p -- predio catastro
            on p.id_catastro = c.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_proceso.eac eab -- eac base (origen)
            on eab.eac = p.eac_base
      left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
            on ipc.moneda1 = eab.moneda
           and ipc.moneda2 = c.moneda
      left join av30_general.cambio_moneda ipc_av_ex_vigente
            on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
           and ipc_av_ex_vigente.moneda2 = c.moneda
     where c.id_catastro = p_id_catastro
       and c.activo = 1) a
      join av30_proceso.tasas t
            on t.eac = a.eac_base
           and t.cod_comuna = a.cod_comuna
           and t.cod_destino = a.cod_destino;

    call cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_cuota_sag');
end;
//

delimiter ;
