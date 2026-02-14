truncate table av30_proceso.tasas_eac;

load data infile '/Users/Shared/uso_coeficiente.csv'
into table av30_proceso.coeficiente
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    coeficiente,
    serie,
    detalle,
    tipo,
    vers,
    nombre_coeficiente,
    @ano_inicio,
    @ano_fin
) set
    ano_inicio = nullif(@ano_inicio, ''),
    ano_fin = nullif(@ano_fin, '');
commit;
