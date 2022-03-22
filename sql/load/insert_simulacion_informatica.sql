delimiter ;
drop procedure if exists insert_simulacion_informatica;

delimiter //
create 
-- definer = jnavarro 
procedure insert_simulacion_informatica(
    p_simulacion int,
    p_tipo varchar(5)
)
modifies sql data
begin
    declare l_id_simulacion int;

    insert into simulacion(
           eac,
           origen,
           simulacion,
           tipo,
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
           avaluo_cambio_tasa_anterior
    )
    select 
           eac,
           'I',              -- origen
           p_simulacion,
           p_tipo,
           0,                -- es_final
           'simulacion Inf', -- descripcion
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
           avaluo_cambio_tasa_anterior
      from simulacion
     where id = -1;

    set l_id_simulacion = last_insert_id();

    call insert_simulacion(l_id_simulacion);
    commit;
    
    /*
    call crea_salida_predios(l_id_simulacion);
    commit;
    
    call crea_salida_lineas(l_id_simulacion);
    commit;
    */
end;
//

delimiter ;
