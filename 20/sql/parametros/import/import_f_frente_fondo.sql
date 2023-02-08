delete 
  from avaluo20.factor_frente_fondo
 where id_proceso = -1;

load data infile 'import/param/factor_frente_fondo.csv'
into table avaluo20.factor_frente_fondo
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    inicio_cuo,
    @fin_cuo,
    factor
)
set fin_cuo = nullif(trim(@fin_cuo), '');
commit;
