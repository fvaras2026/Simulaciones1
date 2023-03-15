delete 
  from avaluo30.factor_superficie
 where id_proceso = -1;

load data infile 'import/param/factor_superficie.csv'
into table avaluo30.factor_superficie
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    cod_ah,
    superficie_desde,
    @superficie_hasta,
    factor
)
set superficie_hasta = nullif(trim(@superficie_hasta), '');
commit;
