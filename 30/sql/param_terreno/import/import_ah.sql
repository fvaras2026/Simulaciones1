delete 
  from av30_param_terreno.area_homogenea
 where id_proceso = -1;

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/ah.csv'
-- load data infile 'import/param/area_homogenea.csv'
into table av30_param_terreno.area_homogenea
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @llave,
    @eac,
    valor_uf, 
    @cod_comuna,
    @dr,
    @comuna,
    cod_ah,
    @valor,
    @rango_min,
    @rango_max,
    @rango_superficie,
    @uf,
    @fecha_uf,
    @dummy
)
set cod_comuna = lpad(@cod_comuna, 5, '0'),
    superficie_maxima = cast(replace(@rango_max, '.', '') as decimal(12,2));
commit;
