truncate table av30_proceso.tipo_serie;

load data infile '/Users/Shared/tipo_serie.csv'
into table av30_proceso.tipo_serie
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo,
    detalle,
    nombre,
    num_cuotas,
    procesa_suelo,
    procesa_terreno,
    incluye_sobretasa,
    incluye_adicional_025
);
commit;
