truncate table av30_general.tipo_carta;

load data infile '/Users/Shared/tipo_carta.csv'
into table av30_general.tipo_carta
character set utf8
fields terminated by '|'
lines terminated by '\n'
ignore 1 rows
(
    serie,
    es_futuro,
    @es_afecto_vigente,
    es_afecto_simulacion,
    @alza_gradual_simulacion,
    tipo_carta
) set
    es_afecto_vigente = nullif(@es_afecto_vigente, ''),
    alza_gradual_simulacion = nullif(@alza_gradual_simulacion, '')
    ;

commit;
