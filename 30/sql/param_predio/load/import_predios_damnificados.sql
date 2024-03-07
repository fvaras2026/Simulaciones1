-- usado para predios agricolas
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/predios_agr_damnificados.csv'
into table av30_param_predio.damnificado
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    estado,
    @eac,
    @avaluo
)
set id_param = 33;

-- usado para predios SNE
load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/predios_sne_damnificados.csv'
into table av30_param_predio.damnificado
character set utf8
fields terminated by '|'
lines terminated by '\n'
ignore 1 rows
(
    @comuna,
    @manzana,
    @predio
)
set id_param = 34,
    rol = concat(@comuna, @manzana, @predio);
