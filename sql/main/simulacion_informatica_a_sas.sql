source sql/load/load_catastro.sql;
source sql/load/load_simulacion.sql;

call insert_catastro('14');
call insert_simulacion_informatica(89, 'P');

-- source sql/salida/export_salida.sql;
