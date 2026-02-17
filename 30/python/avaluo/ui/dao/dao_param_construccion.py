SQL_FACTOR_CONSTRUCCION_ALTURA_INSERT_ARCHIVO = r'''
load data infile '{archivo}'
into table av30_param_construccion.factor_construccion_altura
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows 
(
    @cod_clase,
    @calidad,
    piso_desde,
    @piso_hasta,
    factor
)
set id_param   = {id_param},
    cod_clase  = trim(@cod_clase),
    calidad    = cast(case when trim(@calidad) = '' then '0' else trim(@calidad) end as decimal(2,0)),
    piso_hasta = nullif(trim(@piso_hasta), '')
'''

SQL_SIN_COEF_ALTURA_INSERT_ARCHIVO = r'''
load data infile '{archivo}'
into table av30_param_construccion.sin_coef_altura
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @cod_comuna,
    @manzana,
    @num_predio
)
set id_param = {id_param},
    rol = concat(lpad(@cod_comuna, 5, '0'),
                 lpad(@manzana,    5, '0'),
                 lpad(replace(@num_predio, '\r', ''), 5, '0')
                )
'''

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
