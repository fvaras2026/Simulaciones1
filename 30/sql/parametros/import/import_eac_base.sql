delete 
  from avaluo30.eac_base
 where id_proceso = -1;

load data infile 'import/param/eac_base.csv'
into table avaluo30.eac_base
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @eac,
    eac_base,
    factor_avaluo_global,
    procesar
);
commit;
