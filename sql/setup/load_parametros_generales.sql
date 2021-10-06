use avaluo;

-- carga de archivos csv:
--     EXENCION.csv
--     DESTINO.csv
--     CONDICION_LINEA_CONSTRUCCION.csv
--     COMUNA.csv
--     EAC.csv
--     EAC_BASE.csv (falta!) (por ahora, local)
--     SIMULACION.csv (por ahora, local)
--     GRUPO_COMUNAL.csv
--     CLASE.csv
--     CALIDAD.csv
--     AREA_HOMOGENEA.csv
--     TASA_COMUNA.csv
--     PISO_COMUNA.csv
--     MAPEO_CLASE_CALIDAD.csv (falta!)
--     FACTOR_SUPERFICIE.csv (falta!)
--     FACTOR_FRENTE_FONDO.csv
--     FACTOR_AVALUO_GLOBAL.csv
--     FACTOR_ALTURA.csv
--     COMUNA_GRUPO_COMUNAL.csv
--     PREDIO.csv, PREDIO_EAC.csv, PROPIEDAD.csv, PREDIO_COMPUESTO.csv, PARTICIPACION_BIEN_COMUN.csv, LINEA.csv (falta!)

/*
drop table if exists beneficio_adulto_mayor cascade;
drop table if exists calidad_linea cascade;
drop table if exists exencion_predio cascade;
drop table if exists factor_comercial cascade;
drop table if exists factor_predio_ah cascade;
drop table if exists sobretasa_predio cascade;
*/

load data infile '/Users/Shared/data/EXENCION.csv' 
into table exencion
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(cod_exencion,descripcion,factor);
commit;

load data infile '/Users/Shared/data/DESTINO.csv' 
into table destino
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(cod_destino,descripcion);
commit;

load data infile '/Users/Shared/data/CONDICION_LINEA_CONSTRUCCION.csv' 
into table condicion_linea_construccion
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(cod_condicion,descripcion,factor);
commit;

load data infile '/Users/Shared/data/COMUNA.csv' 
into table comuna
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(cod_comuna,nombre_comuna);
commit;

load data infile '/Users/Shared/data/EAC.csv' 
into table eac
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(eac,serie,ano,descripcion);
commit;

load data infile '/Users/Shared/data/eac_base.csv' 
into table eac_base
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(eac,eac_base,ipc);
commit;

load data infile '/Users/Shared/data/simulacion.csv' 
into table simulacion
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(eac,
 origen,
 simulacion,
 tipo,
 es_final,
 descripcion,
 fecha_creacion,
 fecha_proceso,
 max_incremento_cuota_1,
 max_incremento_cuota_anual,
 factor_contribucion_adicional,
 tasa_menor,
 tasa_mayor,
 cuota_base_minima,
 ipc_desde_creacion,
 factor_pc,
 factor_linea_terreno,
 factor_linea_construccion,
 piso_ref,
 uf,
 avaluo_exento_hab_anterior,
 avaluo_cambio_tasa_anterior
);
commit;

load data infile '/Users/Shared/data/simulacion_at.csv' 
into table simulacion
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id,
 eac,
 origen,
 simulacion,
 tipo,
 es_final,
 descripcion,
 fecha_creacion,
 fecha_proceso,
 max_incremento_cuota_1,
 max_incremento_cuota_anual,
 factor_contribucion_adicional,
 tasa_menor,
 tasa_mayor,
 cuota_base_minima,
 ipc_desde_creacion,
 factor_pc,
 factor_linea_terreno,
 factor_linea_construccion,
 piso_ref,
 uf,
 avaluo_exento_hab_anterior,
 avaluo_cambio_tasa_anterior
);
commit;

load data infile '/Users/Shared/data/GRUPO_COMUNAL.csv' 
into table grupo_comunal
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_grupo_comunal,factor);
commit;

load data infile '/Users/Shared/data/CLASE.csv' 
into table clase
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_clase,tipo,depreciacion,max_depreciacion,descripcion);
commit;

load data infile '/Users/Shared/data/CALIDAD.csv' 
into table calidad
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_clase,calidad,valor_uf,descripcion);
commit;

load data infile '/Users/Shared/data/AREA_HOMOGENEA.csv' 
into table area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_comuna,cod_ah,nombre_ah,factor,superficie_maxima,valor_uf);
commit;

load data infile '/Users/Shared/data/TASA_COMUNAS.csv' 
into table tasa_comuna
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_comuna,tasa);
commit;

load data infile '/Users/Shared/data/PISO_COMUNA.csv' 
into table piso_comuna
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_comuna,piso);
commit;

/*
load data infile '/Users/Shared/data/MAPEO_CLASE_CALIDAD.csv' 
into table mapeo_clase_calidad
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion_origen,cod_clase_origen,calidad_origen,id_simulacion,cod_clase,calidad);
commit;

load data infile '/Users/Shared/data/FACTOR_SUPERFICIE.csv' 
into table factor_superficie
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_comuna,cod_ah,superficie_desde,superficie_hasta,factor);
commit;
*/

load data infile '/Users/Shared/data/FACTOR_FRENTE_FONDO.csv' 
into table factor_frente_fondo
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,inicio_cuo,fin_cuo,factor);
commit;

load data infile '/Users/Shared/data/FACTOR_AVALUO_GLOBAL.csv' 
into table factor_avaluo_global
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,eac_origen,factor);
commit;

load data infile '/Users/Shared/data/FACTOR_ALTURA.csv' 
into table factor_altura
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_comuna,cod_ah,piso_desde,piso_hasta,factor);
commit;

load data infile '/Users/Shared/data/COMUNA_GRUPO_COMUNAL.csv' 
into table comuna_grupo_comunal
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,cod_grupo_comunal,cod_comuna);
commit;

