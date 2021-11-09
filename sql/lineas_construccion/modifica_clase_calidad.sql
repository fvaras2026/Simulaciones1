delimiter ;
drop procedure if exists modifica_clase_calidad;

delimiter //
create procedure modifica_clase_calidad(
    p_id_simulacion int
) modifies sql data
begin
    -- Realiza cambios de clase/calidad, desde EAC anterior (esto debe realizarse inicialmente, 
    -- es anterior al avaluo de lineas)
    --   se registra (SIM_LINEA.COD_CLASE_MAPEO, SIM_LINEA.CALIDAD_MAPEO) de acuerdo a tabla MAPEO_CLASE_CALIDAD
    --   se registra SIM_LINEA.CALIDAD_PARTICULAR de acuerdo a tabla CALIDAD_LINEA
    
    -- se registra cod_clase_mapeo, calidad_mapeo, a partir de mapeo_clase_calidad
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      join simulacion sim
            on sim.eac = pre.eac_base
           and sim.es_final = 1 
      join mapeo_clase_calidad mcc
            on mcc.id_simulacion_origen = sim.id
           and mcc.cod_clase_origen = lin.cod_clase_catastro
           and mcc.calidad_origen = lin.calidad_catastro
           and mcc.id_simulacion = p_id_simulacion
       set lin.cod_clase_mapeo = mcc.cod_clase,
           lin.calidad_mapeo = mcc.calidad
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo = 'CO';
       and lin.tipo_construccion = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'modifica_clase_calidad.update 1/2 finalizado');
    commit;

    -- se registra sim_linea.calidad_particular a partir de calidad_linea
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      left join calidad_linea cli_lin -- calidad configurada a nivel de linea
            on cli_lin.id_simulacion = p_id_simulacion
           and cli_lin.rol = pre.rol_actual
           and cli_lin.num_linea = lin.num_linea
      left join calidad_linea cli_pre -- calidad configurada a nivel de predio
            on cli_pre.id_simulacion = p_id_simulacion
           and cli_pre.rol = pre.rol_actual
           and cli_pre.num_linea is null
      left join calidad_linea cli_man -- calidad configurada a nivel de manzana
            on cli_man.id_simulacion = p_id_simulacion
           and cli_man.cod_comuna = pre.cod_comuna_actual
           and cli_man.manzana = pre.manzana_actual
           and cli_man.rol is null
           and cli_man.num_linea is null
      left join calidad_linea cli_com -- calidad configurada a nivel de comuna
            on cli_com.id_simulacion = p_id_simulacion
           and cli_com.cod_comuna = pre.cod_comuna_actual
           and cli_com.manzana is null
           and cli_com.rol is null
           and cli_com.num_linea is null
       set lin.calidad_particular = coalesce(cli_lin.calidad,
                                             cli_pre.calidad,
                                             cli_man.calidad,
                                             cli_com.calidad)
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo = 'CO'
       and lin.tipo_construccion = 1
       and (cli_lin.id_simulacion is not null or
            cli_pre.id_simulacion is not null or
            cli_man.id_simulacion is not null or
            cli_com.id_simulacion is not null);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'modifica_clase_calidad.update 2/2 finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'modifica_clase_calidad() finalizado');
    commit;
end;
//

delimiter ;
