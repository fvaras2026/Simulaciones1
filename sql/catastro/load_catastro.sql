truncate table stg_predio;
truncate table stg_linea;
truncate table stg_bien_comun;

source sql/load/load_predios.sql;
source sql/load/load_lineas.sql;
source sql/load/load_bienes_comunes.sql;

call insert_predios('14');
insert into log(texto) values('predios insertados');
commit;

call insert_bienes_comunes('14');
insert into log(texto) values('bienes comunes insertados');
commit;

call update_predios('14');
insert into log(texto) values('predios actualizados');
commit;

call insert_lineas('14');
insert into log(texto) values('lineas insertadas');
commit;
