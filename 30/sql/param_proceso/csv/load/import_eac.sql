truncate table av30_proceso.eac;

load data infile '/Users/Shared/eac.csv'
into table av30_proceso.eac
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    eac,
    serie,
    detalle,
    ano,
    descripcion,
    @moneda,
    procesa_solo_sne,
    @max_incremento_cuota_1,
    @max_incremento_cuota_n,
    eac_negocio
) set
    moneda = nullif(@moneda, ''),
    max_incremento_cuota_1 = nullif(@max_incremento_cuota_1, ''),
    max_incremento_cuota_n = nullif(@max_incremento_cuota_n, '');
commit;
