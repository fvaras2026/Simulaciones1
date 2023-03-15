delete 
  from avaluo30.piso_comuna
 where id_proceso = -1;

load data infile 'import/param/piso_comuna.csv'
into table avaluo30.piso_comuna
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    piso
);
commit;
