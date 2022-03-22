-- carga tablas stg_bien_comun, stg_linea, stg_predio

source sql/load/load_bienes_comunes.sql;
source sql/load/load_lineas.sql;
source sql/load/load_predios.sql;
source sql/load/load_contribuciones.sql;

-- lo que sigue es previo a insert_catastro():
source sql/load/truncate_catastro.sql;

insert into log(texto) values('load_catastro.sql: load catastro realizado');
commit;
