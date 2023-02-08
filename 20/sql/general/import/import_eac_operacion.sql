truncate table avaluo20.eac_operacion;

load data infile 'import/general/eac_operacion.csv'
into table avaluo20.eac_operacion
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    eac
);
commit;
