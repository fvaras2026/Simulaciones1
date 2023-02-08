use avaluo20;

-- carga tablas de parametros

source sql/catastro/export/export_bien_comun.sql;
source sql/catastro/export/export_contribucion.sql;
source sql/catastro/export/export_linea.sql;
source sql/catastro/export/export_predio.sql;
source sql/catastro/export/export_proceso.sql;

insert into log(texto) values('export_catastro.sql: export catastro realizado');
commit;
