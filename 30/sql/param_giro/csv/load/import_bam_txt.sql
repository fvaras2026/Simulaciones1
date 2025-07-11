load data infile '/Users/Shared/bam.txt'
into table av30_param_giro.bam
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
(@linea)
set id_param = ?,
    rol = substr(@linea, 1, 15),
    contribucion_neta = convert(substr(@linea, 18, 13), decimal(13)),
    contribucion_adicional = convert(substr(@linea, 31, 13), decimal(13));