delete 
  from av30_param_suelo.rebaja_camino
 where id_proceso = -1;

load data infile 'import/param/suelo/rebaja_camino.csv'
into table av30_param_suelo.rebaja_camino
character set utf8
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(
    @cod_grupo_comunas,
    tipo_camino,
    distancia_desde,
    @distancia_hasta,
    porcentaje_deduccion
)
set cod_grupo_comunas = nullif(trim(@cod_grupo_comunas), ''),
    distancia_hasta = nullif(trim(@distancia_hasta), '')
;
commit;
