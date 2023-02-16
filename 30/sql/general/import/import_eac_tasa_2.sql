truncate table avaluo30.eac_tasa_2;

load data infile 'import/general/eac_tasa_2.csv'
into table avaluo30.eac_tasa_2
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    eac, 
    @cod_comuna,
    @cod_destino,
    @avaluo1,
    @tasa1,
    @avaluo2,
    @tasa2
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    cod_destino = nullif(trim(@cod_destino), ''),
    avaluo1 = nullif(trim(@avaluo1), ''),
    tasa1 = nullif(trim(@tasa1), ''),
    avaluo2 = nullif(trim(@avaluo2), ''),
    tasa2 = nullif(trim(@tasa2), '');
commit;
