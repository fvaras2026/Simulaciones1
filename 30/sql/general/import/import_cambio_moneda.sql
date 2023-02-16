truncate table avaluo30.cambio_moneda;

load data infile 'import/general/cambio_moneda.csv'
into table avaluo30.cambio_moneda
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    moneda1, 
    moneda2,
    factor_actualizacion
);
commit;
