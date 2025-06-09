truncate table av30_general.cambio_moneda;

load data infile '/Users/Shared/cambio_moneda.csv'
into table av30_general.cambio_moneda
character set utf8
fields terminated by '|'
lines terminated by '\n'
ignore 1 rows
(
    moneda1, 
    moneda2,
    factor_actualizacion
);
commit;
