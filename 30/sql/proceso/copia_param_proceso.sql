use avaluo30;

delimiter ;
drop procedure if exists avaluo30.copia_param_proceso;

delimiter //

create 
-- definer = jnavarro 
procedure copia_param_proceso(
    p_nombre_origen varchar(100),
    p_nombre_destino varchar(100)
)
modifies sql data
begin
    insert into av30_proceso.param_proceso(
           nombre,
           eac,
           es_simulacion0,
           factor_terreno,
           factor_construccion,
           ano_depreciacion,
           moneda_simulacion,
           beneficio_casa_patronal,
           moneda_beneficio_casa_patronal,
           monto_exencion,
           moneda_monto_exencion,
           monto_tasa_baja,
           moneda_monto_tasa_baja,
           exencion_plenos_derechos,
           moneda_exencion_plenos_derechos,
           cuota_base_minima,
           moneda_cuota_base_minima,
           usa_datos_catastro,
           calcula_factor_frente_fondo
    )
    select p_nombre_destino,
           eac,
           es_simulacion0,
           factor_terreno,
           factor_construccion,
           ano_depreciacion,
           moneda_simulacion,
           beneficio_casa_patronal,
           moneda_beneficio_casa_patronal,
           monto_exencion,
           moneda_monto_exencion,
           monto_tasa_baja,
           moneda_monto_tasa_baja,
           exencion_plenos_derechos,
           moneda_exencion_plenos_derechos,
           cuota_base_minima,
           moneda_cuota_base_minima,
           usa_datos_catastro,
           calcula_factor_frente_fondo
      from av30_proceso.param_proceso
     where nombre = p_nombre_origen;
end;
//

delimiter ;
