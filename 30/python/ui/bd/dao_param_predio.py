SQL_PREDIO_SNE_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_predio.sne
character set utf8
fields terminated by '|'
lines terminated by '\n' 
(
    rol
)
set id_param = {id_param}
'''

SQL_UBICACION_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_predio.ubicacion
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    cod_ubicacion
)
set id_param = {id_param}
'''
