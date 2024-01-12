-- carga valores base sim 65/66
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/diferencia_612_predios.csv'
into table av30_stage.datos_predio
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @comuna,
    @manzana,
    @predio
)
set
 rol = concat(lpad(@comuna,  5, '0'),
              lpad(@manzana, 5, '0'),
              lpad(@predio,  5, '0'));
 