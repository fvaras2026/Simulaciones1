load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/cambios_valor_suelo.csv'
into table av30_stage.valor_suelo
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @dr,
    @comuna,
    @cod_comuna,
    @sector,
    @clase,
    @comuna_sector,
    @comuna_sector_clase,
    @valor_20ene,
    @valor_30nov,
    @variacion,
    valor1,
    valor2,
    valor3,
    @dummy1,
    @dummy2,
    @dummy3,
    @dummy4,
    @dummy5,
    @dummy6
)
set cod_comuna = lpad(@cod_comuna, 5, '0'),
    sector = cast(cast(@sector as unsigned) as char),
    clase = trim(@clase)
;
commit;
