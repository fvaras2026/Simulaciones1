truncate table avl_calculo.cuota_base;
truncate table avl_calculo.cuota_neta;
truncate table avl_calculo.cuota_semestral;
truncate table avl_calculo.cuota_sin_alza_gradual;
truncate table avl_calculo.cuota_sobretasa_025;
truncate table avl_calculo.cuota_sobretasa_100;
truncate table avl_calculo.exencion_coeficiente;
truncate table avl_calculo.exencion_destino;
truncate table avl_calculo.exencion_hijos;
truncate table avl_calculo.giro_vigente_actualizado;
truncate table avl_calculo.avaluo_exento;
truncate table avl_calculo.avaluo_total;
truncate table avl_calculo.avaluo_hijos;
truncate table avl_calculo.avaluo_bienes_comunes;
truncate table avl_calculo.avaluo_lineas;
truncate table avl_calculo.coeficiente_linea;
truncate table avl_calculo.coeficiente_predio;
truncate table avl_calculo.linea;
truncate table avl_calculo.linea_construccion;
truncate table avl_calculo.linea_terreno;

truncate table avl_proceso.bien_comun;
truncate table avl_proceso.linea;
delete from avl_proceso.predio;
commit;

call avl_proceso.reavaluo_pkg.insert_predios(41);
call avl_proceso.reavaluo_pkg.insert_lineas(41);
call avl_proceso.reavaluo_pkg.insert_bienes_comunes(41);
commit;

call avl_calculo.calculo_terreno_pkg.calcula_avaluo_terreno(41);
call avl_calculo.calculo_construccion_pkg.calcula_avaluo_construccion(41);
call avl_calculo.calculo_avaluo_pkg.calcula_avaluo_lineas(41);
call avl_calculo.calculo_avaluo_pkg.calcula_avaluo_bienes_comunes(41);
call avl_calculo.calculo_avaluo_pkg.calcula_avaluo_hijos(41);
call avl_calculo.calculo_avaluo_pkg.calcula_avaluo_total(41);
commit;