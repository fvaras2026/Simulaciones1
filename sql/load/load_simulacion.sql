-- carga tablas stg_sim_bien_comun, stg_sim_linea, stg_sim_predio

source sql/load/load_sim_bienes_comunes.sql;
source sql/load/load_sim_lineas.sql;
source sql/load/load_sim_predios.sql;

source ddl/create_tables_tmp.sql;

insert into log(texto) values('load_simulacion.sql: load simulacion realizado');
