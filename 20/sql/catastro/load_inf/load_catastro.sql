-- carga tablas stg_bien_comun, stg_linea, stg_predio desde salida Informatica

use avaluo20_stage;

source sql/catastro/load_inf/load_bienes_comunes.sql;
source sql/catastro/load_inf/load_contribuciones.sql;
source sql/catastro/load_inf/load_lineas.sql;
source sql/catastro/load_inf/load_predios.sql;

insert into avaluo20.log(texto) values('load_inf/load_catastro.sql: load catastro realizado');
commit;
