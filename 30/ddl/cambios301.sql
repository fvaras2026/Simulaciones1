-- 14/08/2025:

update av30_simulacion.exenciones_y_tasas et
   set monto_cambio_tasa = 169144585
 where id_proceso = 23;

update av30_simulacion.exenciones_y_tasas
   set monto_cambio_tasa_vigente =
           monto_cambio_tasa * avaluo_habitacional_vigente / avaluo_habitacional_simulacion
 where id_proceso = 23;

update av30_simulacion.exenciones_y_tasas
   set monto_cambio_tasa_vigente = 138303014
 where id_proceso > 23;

update av30_simulacion.exenciones_y_tasas
   set monto_cambio_tasa =
           monto_cambio_tasa_vigente * avaluo_habitacional_simulacion / avaluo_habitacional_vigente 
 where id_proceso > 23;

drop procedure if exists avaluo30.registra_tasas;

alter table av30_proceso.param_proceso 
    change column monto_tasa_baja monto_cambio_tasa decimal(20,0),
    change column moneda_monto_tasa_baja moneda_monto_cambio_tasa decimal(5,0);

alter table av30_proceso.proceso 
    drop column monto_tasa_baja,
    drop column monto_tasa_baja_con_variacion,
    drop column monto_tasa_baja_con_ipc,
    drop column monto_exencion,
    drop column monto_exencion_con_variacion,
    drop column monto_exencion_con_ipc,
    drop column variacion_avaluo_no_futuro;

alter table av30_proceso.proceso 
    change column moneda_construccion z_moneda_construccion decimal(5,0),
    change column moneda_terreno z_moneda_terreno decimal(5,0),
    change column avaluo_vigente z_avaluo_vigente decimal(20,0),
    change column avaluo_simulado z_avaluo_simulado decimal(20,0),
    change column monto_exencion_base z_monto_exencion_base decimal(20,0),
    change column monto_exencion_ext z_monto_exencion_ext decimal(20,0),
    change column monto_tasa_baja_base z_monto_tasa_baja_base decimal(20,0),
    change column monto_tasa_baja_ext z_monto_tasa_baja_ext decimal(20,0);

alter table av30_proceso.param_proceso 
    add monto_exencion_vigente decimal(20,0),
    add monto_cambio_tasa_vigente decimal(20,0),
    add tasa_agricola decimal(5,3),
    add tasa_habitacional_tramo1 decimal(5,3),
    add tasa_habitacional_tramo2 decimal(5,3),
    add tasa_no_habitacional decimal(5,3);
