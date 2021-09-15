use avaluo;

-- ddl estructura
source ddl/create_tables.sql;
source ddl/create_foreign_keys.sql;

-- ddl programas
source sql/avaluo_exento/calcula_avaluo_exento.sql;
source sql/avaluo_exento/calcula_avaluo_exento_anterior.sql;
source sql/avaluo_exento/calcula_factor_exencion.sql;
source sql/contribuciones/calcula_contribuciones.sql;
source sql/lineas_terreno/calcula_avaluo_lineas_terreno.sql;
source sql/montos_proyectados/calcula_avaluo_proyectado.sql;
source sql/predios/calcula_avaluo_predios.sql;
source sql/setup/crea_simulacion.sql;

-- carga inicial
source sql/setup/setup.sql;
source sql/setup/pruebas.sql;

-- proceso
call crea_simulacion('14', 'P', 'prueba', @simulacion);
call calcula_avaluo_lineas_terreno('14', 0);
call calcula_avaluo_predios('14', 0);
call calcula_avaluo_proyectado('14', 0);
call calcula_factor_exencion('14', 0);
call calcula_avaluo_exento_anterior('14', 0);
call calcula_avaluo_exento('14', 0);
call calcula_contribuciones('14', 0);
