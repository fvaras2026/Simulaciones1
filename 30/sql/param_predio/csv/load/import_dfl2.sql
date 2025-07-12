load data infile '/Users/Shared/dfl2.txt' 
into table av30_param_predio.dfl2
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 id_param = ?,
 rol = substr(@linea, 1, 15),
 fraccion_dfl2 = convert(substr(@linea, 21, 4), decimal(4)) / 10000.0 ;
