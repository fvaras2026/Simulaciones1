use avaluo20_stage;

source sql/load_general/load_casos_excepcionales.sql;
source sql/load_general/load_rol_cnp.sql;

-- pendiente carga de (por ahora realice una copia desde version original):
--   direccion_regional
--   comuna
--   condicion_linea_construccion
--   destino
--   exencion

insert into avaluo20.log(texto) values('load_general.sql: load realizado');
commit;
