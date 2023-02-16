-- import tablas generales
source sql/general/import/import_cambio_moneda.sql;
source sql/general/import/import_caso_excepcional.sql;
source sql/general/import/import_clase_definicion.sql;
source sql/general/import/import_direccion_regional.sql;
source sql/general/import/import_comuna.sql;
source sql/general/import/import_condicion_construccion.sql;
source sql/general/import/import_destino.sql;
source sql/general/import/import_eac.sql;
source sql/general/import/import_eac_operacion.sql;
source sql/general/import/import_eac_tasa.sql;
source sql/general/import/import_eac_tasa_2.sql;
source sql/general/import/import_exencion.sql;
source sql/general/import/import_rol_cambio_comuna.sql;

insert into log(texto) values('import_general.sql: import general realizado');
commit;
