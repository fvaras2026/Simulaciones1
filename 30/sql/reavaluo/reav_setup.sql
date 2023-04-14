use avaluo30;

-- reav_setup: realiza setup para diferentes procesamientos

delimiter ;
drop procedure if exists avaluo30.reav_setup13;
drop procedure if exists avaluo30.reav_setup15;

delimiter //

create 
-- definer = jnavarro
procedure reav_setup13(
) modifies sql data
begin
    call set_eac_operacion('13');

    update av30_proceso.proceso
       set eac = '13',
           factor_construccion = 1,
           factor_terreno = 1,
           piso_ref = 5,
           exencion_plenos_derechos = 210127,
           tipo_moneda_construccion = '$',
           tipo_moneda_terreno = '$',
           moneda_construccion = 20192,
           moneda_terreno = 20192,
           moneda_giro = 20201,
           monto_uf = 27953.42,
           usa_datos_catastro = 0,
           calcula_factor_frente_fondo = 0,
           calcula_factor_rebaja_camino = 1,
           calcula_contribuciones = 0,
           calcula_cuota_comparacion = 0
     where id = -1;
end;
//

create 
-- definer = jnavarro
procedure reav_setup15(
) modifies sql data
begin
    call set_eac_operacion('15');

    update av30_proceso.proceso
       set eac = '15',
           factor_construccion = 1,
           factor_terreno = 1,
           piso_ref = 5,
           exencion_plenos_derechos = 210127,
           tipo_moneda_construccion = 'UF',
           tipo_moneda_terreno = '$',
           moneda_construccion = 20212,
           moneda_terreno = 20212,
           moneda_giro = 20231,
           monto_uf = 29766.28,
           usa_datos_catastro = 0,
           calcula_factor_frente_fondo = 0,
           calcula_factor_rebaja_camino = 0,
           calcula_contribuciones = 1,
           calcula_cuota_comparacion = 1,
           ano_depreciacion = null
     where id = -1;
end;
//

delimiter ;
