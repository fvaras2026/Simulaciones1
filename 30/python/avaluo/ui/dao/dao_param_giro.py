SQL_PREDIO_SIN_SOBRETASA_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_giro.sin_sobretasa
character set utf8
fields terminated by ';'
lines terminated by '\n' 
ignore 1 rows
(
    @comuna,
    @manzana,
    @predio
)
set id_param = {id_param},
    rol = concat(lpad(@comuna,  5, '0'), 
                 lpad(@manzana, 5, '0'), 
                 lpad(replace(@predio, '\r', ''), 5, '0'))
'''
