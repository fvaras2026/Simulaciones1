-- carga tablas stg_bien_comun, stg_linea, stg_predio desde Data Warehouse

use avaluo20_stage;

source sql/catastro/load_dw/load_bienes_comunes.sql;
source sql/catastro/load_dw/load_lineas.sql;
source sql/catastro/load_dw/load_predios.sql;
source sql/catastro/load_dw/load_predios_ext.sql;

insert into avaluo20.log(texto) values('load_dw/load_catastro.sql: load catastro realizado');
commit;
