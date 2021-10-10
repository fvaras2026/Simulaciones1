use avaluo;

-- ddl estructura
source ddl/create_tables.sql;
source ddl/create_foreign_keys.sql;
source ddl/create_indexes.sql;
source ddl/create_viewss.sql;

-- ddl programas
source scripts/compila_programas.sql;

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