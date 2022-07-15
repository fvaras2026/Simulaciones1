use avaluo20;

delimiter ;
drop procedure if exists insert_simulacion;

delimiter //
create 
-- definer = jnavarro 
procedure insert_simulacion(
    p_simulacion int,
    p_proceso_catastro int,
    p_origen varchar(5),
    p_tipo varchar(20),
    p_tipo_simulacion varchar(5),
    p_descripcion varchar(100),
    out p_id_proceso int
)
modifies sql data
begin
    declare l_tiempo datetime(3);
    
    set l_tiempo := current_time(3);
    
    insert into proceso(
           eac,
           origen,
           simulacion,
           proceso_catastro,
           tipo,
           tipo_simulacion,
           es_final,
           descripcion,
           fecha_creacion,
           fecha_proceso,
           max_incremento_cuota_1,
           max_incremento_cuota_anual,
           factor_contribucion_adicional,
           tasa_menor,
           tasa_mayor,
           cuota_base_minima,
           ipc_desde_creacion,
           factor_pc,
           factor_linea_terreno,
           factor_linea_construccion,
           factor_r,
           piso_ref,
           uf,
           avaluo_exento_hab_anterior,
           avaluo_cambio_tasa_anterior,
           avaluo_exento_hab_ext,
           avaluo_cambio_tasa_ext,
           avaluo_no_agricola_exencion_total
    )
    select 
           eac,
           p_origen,
           p_simulacion,
           p_proceso_catastro,
           p_tipo,
           p_tipo_simulacion,
           0,         -- es_final
           p_descripcion,
           now(),
           sysdate(), -- revisar esto!
           max_incremento_cuota_1,
           max_incremento_cuota_anual,
           factor_contribucion_adicional,
           tasa_menor,
           tasa_mayor,
           cuota_base_minima,
           ipc_desde_creacion,
           factor_pc,
           factor_linea_terreno,
           factor_linea_construccion,
           factor_r,
           piso_ref,
           uf,
           avaluo_exento_hab_anterior,
           avaluo_cambio_tasa_anterior,
           avaluo_exento_hab_ext,
           avaluo_cambio_tasa_ext,
           avaluo_no_agricola_exencion_total
      from proceso
     where id = -1;

    set p_id_proceso = last_insert_id();
    
    call inicia_tarea_en_tiempo(p_id_proceso, '0', 'insert_simulacion', l_tiempo);
    
    call cierra_tarea(p_id_proceso, '0', 'insert_simulacion');
end;
//

delimiter ;
