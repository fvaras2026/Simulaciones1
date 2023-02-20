delete 
  from avaluo30.factor_altura
 where id_proceso = -1;

load data infile 'import/param/factor_altura.csv'
into table avaluo30.factor_altura
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    cod_ah,
    piso_desde,
    @piso_hasta,
    factor
)
set piso_hasta = nullif(trim(@piso_hasta), '');
commit;
