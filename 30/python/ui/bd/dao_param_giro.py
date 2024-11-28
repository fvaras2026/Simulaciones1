SQL_PREDIO_SIN_SOBRETASA_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_giro.sin_sobretasa
character set utf8
fields terminated by '|'
lines terminated by '\n' 
(
    rol
)
set id_param = {id_param}
'''
