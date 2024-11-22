-- procedimiento utilitario, por eso esta fuera de paquete, ver si se justifica
create or replace procedure avl_param.copia_parametros(
    p_id_parametros integer,
    p_descripcion varchar2 default null,
    p_set_activo integer default 1
) is 
begin
    -- se desactivan otros parametros si corresponde
    if p_set_activo = 1 then
        update avl_param.parametros
           set activo = 0
         where id_reavaluo in (select id_reavaluo
                                 from avl_param.parametros
                                where id = p_id_parametros)
           and activo = 1;
    end if;

    -- se copia el conjunto de parametros
    insert into avl_param.parametros(
           id_reavaluo,
           fecha_desde,
           fecha_hasta,
           activo,
           descripcion,
           es_simulacion0,
           factor_terreno,
           factor_construccion,
           moneda_simulacion,
           beneficio_casa_patronal,
           monto_exencion,
           monto_exencion_plenos_derechos,
           tasa,
           tasa_baja,
           monto_cambio_tasa,
           cuota_base_minima,
           cuota_vigente_minima,
           id_param_bam,
           id_param_coef_altura,
           id_param_coef_distancia_camino,
           id_param_coef_depreciacion,
           id_param_coef_superficie,
           id_param_comuna_exenta,
           id_param_datos_terreno_linea,
           id_param_datos_terreno_predio,
           id_param_factor_avaluo_global,
           id_param_factor_construccion,
           id_param_valor_construccion,
           id_param_valor_suelo,
           id_param_valor_terreno,
           id_param_predio_confirmado,
           id_param_predio_sin_sobretasa,
           id_param_ubicacion,
           id_param_tasa
    )
    select id_reavaluo,
           fecha_desde,
           fecha_hasta,
           case when p_set_activo = 1 then 1 else 0 end,
           coalesce(p_descripcion, descripcion),
           es_simulacion0,
           factor_terreno,
           factor_construccion,
           moneda_simulacion,
           beneficio_casa_patronal,
           monto_exencion,
           monto_exencion_plenos_derechos,
           tasa,
           tasa_baja,
           monto_cambio_tasa,
           cuota_base_minima,
           cuota_vigente_minima,
           id_param_bam,
           id_param_coef_altura,
           id_param_coef_distancia_camino,
           id_param_coef_depreciacion,
           id_param_coef_superficie,
           id_param_comuna_exenta,
           id_param_datos_terreno_linea,
           id_param_datos_terreno_predio,
           id_param_factor_avaluo_global,
           id_param_factor_construccion,
           id_param_valor_construccion,
           id_param_valor_suelo,
           id_param_valor_terreno,
           id_param_predio_confirmado,
           id_param_predio_sin_sobretasa,
           id_param_ubicacion,
           id_param_tasa
      from avl_param.parametros
     where id = p_id_parametros;
end copia_parametros;
/
