truncate table av30_stage.predio_sim;

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim00/simpreeac.csv'
into table av30_stage.predio_sim
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
       @comuna,
       @manzana,
       @predio,
       @eac,
       @cod_destino,
       @inicio_vigencia,
       @fin_vigencia,
       @ubicacion,
       @coef_rebaja_camino,
       avaluo,
       avaluo_exento,
       @tipo_exencion,
       avaluo_terreno,
       avaluo_construccion,
       @exencion_1,
       @exencion_2,
       @fin_exencion_1,
       @fin_exencion_2,
       @grupo_comunal,
       @ind_otro,
       @es_bien_comun,
       @tiene_bien_comun,
       @es_padre,
       @eac_padre,
       @comuna_cnp_padre,
       @manzana_cnp_padre,
       @predio_cnp_padre,
       @num_hijos,
       @unidades_bien_comun_1,
       @unidades_bien_comun_2,
       @tipo_anulacion_sobretasa,
       @avaluo_global,
       @avaluo_global_anterior,
       @area_homogenea,
       @ind_abandono,
       @periodo_inicio_sobretasa,
       @periodo_fin_sobretasa,
       @porcentaje_exencion_1,
       @porcentaje_exencion_2,
       @piso_maximo,
       @marca_declaracion_municipal
)
set rol = concat(@comuna, @manzana, @predio);
