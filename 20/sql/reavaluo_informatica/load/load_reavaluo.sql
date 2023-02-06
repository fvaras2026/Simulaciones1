-- carga tablas stg_sim_bien_comun, stg_sim_linea, stg_sim_predio

use avaluo20_stage;

source sql/load_reavaluo/load_bienes_comunes_reavaluo.sql;
source sql/load_reavaluo/load_lineas_reavaluo.sql;
source sql/load_reavaluo/load_predios_reavaluo.sql;

-- source ddl/create_tables_tmp.sql;

insert into avaluo20.log(texto) values('load_reavaluo.sql: load reavaluo realizado');
