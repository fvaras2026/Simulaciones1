use avaluo20;

-- carga tablas de parametros

source sql/general/export/export_cambio_moneda.sql;
source sql/general/export/export_caso_excepcional.sql;
source sql/general/export/export_clase_definicion.sql;
source sql/general/export/export_comuna.sql;
source sql/general/export/export_condicion_construccion.sql;
source sql/general/export/export_destino.sql;
source sql/general/export/export_direccion_regional.sql;
source sql/general/export/export_eac_operacion.sql;
source sql/general/export/export_eac.sql;
source sql/general/export/export_eac_tasa.sql;
source sql/general/export/export_eac_tasa_2.sql;
source sql/general/export/export_exencion.sql;
source sql/general/export/export_rol_cambio_comuna.sql;

insert into log(texto) values('export_general.sql: export general realizado');
commit;
