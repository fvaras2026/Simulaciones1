truncate table avaluo30.eac_tasa;

load data infile 'import/general/eac_tasa.csv'
into table avaluo30.eac_tasa
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    eac, 
    @cod_comuna,
    @cod_destino,
    @desde_avaluo,
    @hasta_avaluo,
    tasa
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    cod_destino = nullif(trim(@cod_destino), ''),
    desde_avaluo = nullif(trim(@desde_avaluo), ''),
    hasta_avaluo = nullif(trim(@hasta_avaluo), '');
commit;
