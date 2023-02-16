use avaluo;

load data infile '/Users/Shared/data/catastro/predio.csv' 
into table predio
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(rol,cod_comuna,manzana,num_predio,direccion);
commit;

load data infile '/Users/Shared/data/catastro/predio_eac.csv' 
into table predio_eac
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@eac,
 rol,
 eac_base,
 tipo,
 cod_destino,
 cod_ubicacion,
 afecto,
 superficie,
 anulacion_sobretasa,
 esta_abandonado,
 ano_vigencia_desde,
 @ano_vigencia_hasta,
 @piso_maximo,
 @cod_exencion1,
 @ano_exencion1,
 @cod_exencion2,
 @ano_exencion2,
 avaluo_total_anterior,
 avaluo_exento_anterior)
set 
  eac = '14',
  ano_vigencia_hasta = nullif(@ano_vigencia_hasta, ''),
  piso_maximo = nullif(@piso_maximo, ''),
  cod_exencion1 = nullif(@cod_exencion1, ''),
  ano_exencion1 = nullif(@ano_exencion1, ''),
  cod_exencion2 = nullif(@cod_exencion2, ''),
  ano_exencion2 = nullif(@ano_exencion2, ''),
  avaluo_exento_anterior = nullif(@avaluo_exento_anterior, '')
  ;
commit;

load data infile '/Users/Shared/data/catastro/PREDIO_COMPUESTO.csv' 
into table predio_compuesto
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@eac,rol_predio,rol_parte)
set eac = '14';
commit;

load data infile '/Users/Shared/data/catastro/PARTICIPACION_BIEN_COMUN.csv' 
into table participacion_bien_comun
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@eac,rol_predio,rol_bien_comun,factor_prorrateo)
set eac = '14';
commit;

alter table sim_linea drop foreign key fk_sliclc;

load data infile '/Users/Shared/data/catastro/LINEA.csv' 
into table linea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@eac,
 rol,
 num_linea,
 tipo,
 ano_construccion,
 superficie,
 @frente,
 @numero_piso,
 @cod_ah,
 cod_excepcion,
 @factor_excepcion,
 factor_otros,
 cod_clase,
 calidad,
 cod_condicion,
 @factor_condicion)
set 
  eac = '14',
  frente = nullif(@frente, ''),
  numero_piso = nullif(@numero_piso, ''),
  cod_ah = nullif(@cod_ah, ''),
  factor_excepcion = nullif(@factor_excepcion, ''),
  factor_condicion = nullif(@factor_condicion, '')
 ;
commit;

update linea
   set cod_clase = null, calidad = null
 where cod_clase = '';
commit;

update linea
   set factor_condicion = 1
 where factor_condicion is null;

update linea
   set factor_excepcion = 1
 where factor_excepcion is null;
