SQL_FACTOR_CONSTRUCCION_ALTURA_LOAD = r'''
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
    cod_clase  = nullif(trim(@cod_clase), ''),
    calidad    = case when trim(@calidad) = '' then null else convert(trim(@calidad), decimal(2,0)) end,
    piso_hasta = nullif(trim(@piso_hasta), '')
'''
