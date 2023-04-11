delete 
  from av30_param_suelo.valor_suelo
 where id_proceso = -1;

load data infile 'import/param/suelo/valor_suelo.csv'
into table av30_param_suelo.valor_suelo
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @cod_comuna,
    sector,
    clase,
    valor,
    @v
)
set cod_comuna = lpad(@cod_comuna, 5, '0');
commit;
