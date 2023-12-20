-- load data infile 'import/param/suelo/cambio_suelo.txt'
load data infile 'E:/REAV_SNE_2024/param/ELimina_REAV_SNE.csv'
into table av30_stage.predios_a_eliminar
fields terminated by '|'
lines terminated by '\n'
(@linea)
set rol = lpad(@linea, 15, '0');
