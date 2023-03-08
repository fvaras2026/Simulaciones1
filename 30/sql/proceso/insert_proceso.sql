use avaluo30;

delimiter ;
drop procedure if exists avaluo30.insert_proceso;

delimiter //
create 
-- definer = jnavarro 
procedure insert_proceso(
    p_simulacion int,
    p_id_catastro int,
    p_id_proceso_base int,
    p_origen varchar(5),
    p_tipo varchar(20),
    p_tipo_simulacion varchar(5),
    p_moneda_giro mediumint,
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
           id_catastro,
           tipo,
           tipo_simulacion,
           es_final,
           descripcion,
           fecha_creacion,
           fecha_proceso,
           cuota_base_minima,
           num_cuotas,
           factor_terreno,
           factor_construccion,
           piso_ref,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           monto_uf,
           semestre_uf,
           moneda_giro,
           exencion_plenos_derechos,
           procesa_solo_setup,
           procesa_solo_sne,
           usa_datos_catastro,
           usa_parametros_terreno,
           calcula_factor_frente_fondo,
           calcula_avaluo_exento_habitacional,
           calcula_contribuciones,
           calcula_cuota_comparacion,
           ano_depreciacion
    )
    select 
           eac,
           p_origen,
           p_simulacion,
           p_id_catastro,
           p_tipo,
           p_tipo_simulacion,
           0,         -- es_final
           p_descripcion,
           now(),
           sysdate(), -- revisar esto!
           cuota_base_minima,
           num_cuotas,
           factor_terreno,
           factor_construccion,
           piso_ref,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           monto_uf,
           semestre_uf,
           coalesce(p_moneda_giro, moneda_giro),
           exencion_plenos_derechos,
           procesa_solo_setup,
           procesa_solo_sne,
           usa_datos_catastro,
           usa_parametros_terreno,
           calcula_factor_frente_fondo,
           calcula_avaluo_exento_habitacional,
           calcula_contribuciones,
           calcula_cuota_comparacion,
           ano_depreciacion
      from proceso
     where id = case when p_tipo = 'test' then p_id_catastro else p_id_proceso_base end;

    set p_id_proceso = last_insert_id();
    
    call inicia_tarea_en_tiempo(p_id_proceso, '0', 'insert_proceso', l_tiempo);
    
    call cierra_tarea(p_id_proceso, '0', 'insert_proceso');
end;
//

delimiter ;
