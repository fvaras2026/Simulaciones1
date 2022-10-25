-- carga tablas stg_bien_comun, stg_linea, stg_predio

use avaluo20_stage;

source sql/load_catastro_csv/load_bienes_comunes_csv.sql;
source sql/load_catastro_csv/load_lineas_csv.sql;
source sql/load_catastro_csv/load_predios_csv.sql;
source sql/load_catastro_csv/load_predios_ext_csv.sql;

insert into avaluo20.log(texto) values('load_catastro_csv.sql: load catastro realizado');
commit;
