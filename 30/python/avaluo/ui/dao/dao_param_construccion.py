SQL_VALOR_CONSTRUCCION_INSERT_ARCHIVO = r'''
load data infile '{archivo}'
into table av30_param_construccion.valor_construccion
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows 
(
    @cod_clase,
    @calidad,
    @valor
)
set id_param  = {id_param},
    cod_clase = trim(@cod_clase),
    calidad   = cast(case when trim(@calidad) = '' then '0' else trim(@calidad) end as decimal(2,0)),
    valor     = nullif(trim(@valor), '')
'''
