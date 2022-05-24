-- carga tablas stg_bien_comun, stg_linea, stg_predio

use avaluo20_stage;

source sql/load_catastro/load_bienes_comunes.sql;
source sql/load_catastro/load_contribuciones.sql;
source sql/load_catastro/load_lineas.sql;
source sql/load_catastro/load_predios.sql;

insert into avaluo20.log(texto) values('load_catastro.sql: load catastro realizado');
commit;
