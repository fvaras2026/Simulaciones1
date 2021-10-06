use avaluo;

-- ddl estructura
source ddl/create_tables.sql;
source ddl/create_foreign_keys.sql;
source ddl/create_indexes.sql;

-- ddl programas
source sql/avaluo_exento/calcula_avaluo_exento.sql;
source sql/avaluo_exento/calcula_avaluo_exento_anterior.sql;
source sql/avaluo_exento/calcula_factor_exencion.sql;
source sql/contribuciones/calcula_contribuciones.sql;
source sql/lineas_construccion/calcula_avaluo_lineas_construccion.sql;
source sql/lineas_construccion/calcula_factor_comercial.sql;
source sql/lineas_construccion/calcula_factor_comunal.sql;
source sql/lineas_construccion/calcula_factor_condicion_especial.sql;
source sql/lineas_construccion/calcula_factor_depreciacion.sql;
source sql/lineas_construccion/modifica_clase_calidad.sql;
source sql/lineas_terreno/calcula_avaluo_lineas_terreno.sql;
source sql/lineas_terreno/calcula_factor_altura.sql;
source sql/lineas_terreno/calcula_factores_excepcion_y_guia.sql;
source sql/lineas_terreno/calcula_factor_frente_fondo.sql;
source sql/lineas_terreno/calcula_factor_superficie.sql;
source sql/montos_proyectados/calcula_avaluo_proyectado.sql;
source sql/predios/calcula_avaluo_predios.sql;
source sql/simulacion/crea_simulacion.sql;
source sql/simulacion/procesa_simulacion.sql;

-- carga inicial
source sql/setup/load_parametros_generales.sql;
-- source sql/setup/load_catastro.sql;
-- source sql/setup/load_parametros_predios.sql;

/*
-- carga inicial
source sql/setup/setup.sql;
source sql/setup/pruebas.sql;

-- proceso
call procesa_simulacion('14', 'A', 'P', 'prueba', @simulacion, @id_simulacion);
*/