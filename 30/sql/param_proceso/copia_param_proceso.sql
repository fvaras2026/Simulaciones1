delimiter ;

drop procedure if exists avaluo30.copia_param_proceso;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.copia_param_proceso(
    p_id int,
    out p_id_creado int
) modifies sql data
begin
    insert into av30_proceso.param_proceso(
           nombre,
           eac,
           es_simulacion0,
           version_factor_superficie,
           exponente_calculo_coef_superficie,
           min_coef_superficie,
           factor_terreno,
           factor_construccion,
           ano_proceso,
           ano_depreciacion,
           moneda_simulacion,
           beneficio_casa_patronal,
           moneda_beneficio_casa_patronal,
           monto_exencion_vigente,
           monto_exencion,
           moneda_monto_exencion,
           monto_cambio_tasa_vigente,
           monto_cambio_tasa,
           moneda_monto_cambio_tasa,
           exencion_plenos_derechos,
           moneda_exencion_plenos_derechos,
           tasa_agricola,
           tasa_habitacional_tramo1,
           tasa_habitacional_tramo2,
           tasa_no_habitacional,
           cuota_vigente_minima,
           moneda_cuota_vigente_minima,
           cuota_base_minima,
           moneda_cuota_base_minima,
           usa_datos_catastro,
           usa_condicion_especial_construccion,
           usa_factor_altura,
           usa_factor_comercial,
           usa_factor_guia_terreno,
           usa_valores_indicados,
           calcula_factor_frente_fondo,
           calcula_monto_exencion)
    select nombre,
           eac,
           es_simulacion0,
           version_factor_superficie,
           exponente_calculo_coef_superficie,
           min_coef_superficie,
           factor_terreno,
           factor_construccion,
           ano_proceso,
           ano_depreciacion,
           moneda_simulacion,
           beneficio_casa_patronal,
           moneda_beneficio_casa_patronal,
           monto_exencion_vigente,
           monto_exencion,
           moneda_monto_exencion,
           monto_cambio_tasa_vigente,
           monto_cambio_tasa,
           moneda_monto_cambio_tasa,
           exencion_plenos_derechos,
           moneda_exencion_plenos_derechos,
           tasa_agricola,
           tasa_habitacional_tramo1,
           tasa_habitacional_tramo2,
           tasa_no_habitacional,
           cuota_vigente_minima,
           moneda_cuota_vigente_minima,
           cuota_base_minima,
           moneda_cuota_base_minima,
           usa_datos_catastro,
           usa_condicion_especial_construccion,
           usa_factor_altura,
           usa_factor_comercial,
           usa_factor_guia_terreno,
           usa_valores_indicados,
           calcula_factor_frente_fondo,
           calcula_monto_exencion
      from av30_proceso.param_proceso p
     where p.id = p_id or p_id = 0
     order by p.id desc 
     limit 1;

    set p_id_creado := last_insert_id();
end;
//

delimiter ;
