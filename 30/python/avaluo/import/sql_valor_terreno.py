SQL_VALOR_TERRENO_LOAD = r'''
load data infile '{archivo}'
into table av30_param_terreno.valor_terreno
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows 
(
    @cod_comuna,
    cod_ah,
    @valor,
    @superficie_minima,
    @superficie_maxima
)
set id_param   = {id_param},
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    valor      = nullif(trim(@valor), ''),
    superficie_minima = nullif(trim(@superficie_minima), ''),
    superficie_maxima = nullif(trim(@superficie_maxima), '')
'''