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
    p_moneda_simulacion mediumint,
    p_descripcion varchar(100),
    out p_id_proceso int
)
modifies sql data
begin
    declare l_tiempo datetime(3);
    
    set l_tiempo := current_time(3);
    
    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_catastro,
           tipo,
           tipo_simulacion,
           es_simulacion0,
           es_final,
           descripcion,
           fecha_proceso,
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           piso_ref,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           moneda_terreno,
           moneda_construccion,
           moneda_simulacion,
           monto_uf,
           beneficio_casa_patronal,
           exencion_plenos_derechos,
           usa_datos_catastro,
           calcula_factor_frente_fondo,
           calcula_factor_rebaja_camino,
           calcula_montos_exencion,
           calcula_contribuciones,
           -- calcula_cuota_comparacion,
           ano_depreciacion
    )
    select 
           eac,
           p_simulacion,
           p_id_catastro,
           p_tipo,
           p_tipo_simulacion,
           es_simulacion0,
           0,         -- es_final
           p_descripcion,
           sysdate(), -- revisar esto!
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           piso_ref,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           moneda_terreno,
           moneda_construccion,
           coalesce(p_moneda_simulacion, moneda_simulacion),
           monto_uf,
           beneficio_casa_patronal,
           exencion_plenos_derechos,
           usa_datos_catastro,
           calcula_factor_frente_fondo,
           calcula_factor_rebaja_camino,
           calcula_montos_exencion,
           calcula_contribuciones,
           -- calcula_cuota_comparacion,
           ano_depreciacion
      from av30_proceso.proceso
     where id = case when p_tipo = 'test' then p_id_catastro else p_id_proceso_base end;

    set p_id_proceso = last_insert_id();
    
    -- si no se define el id del avaluo,
    -- entonces es el mismo proceso
    update av30_proceso.proceso
       set id_avaluo = id
     where id = p_id_proceso
       and id_avaluo is null;
       
    call inicia_tarea_en_tiempo(p_id_proceso, '0', 'insert_proceso', l_tiempo);
    
    call cierra_tarea(p_id_proceso, '0', 'insert_proceso');
end;
//

delimiter ;
