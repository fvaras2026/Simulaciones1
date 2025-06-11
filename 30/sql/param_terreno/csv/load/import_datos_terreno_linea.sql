truncate table av30_param_terreno.datos_terreno_linea;

load data infile '/Users/Shared/datos_terreno_linea.csv'
into table av30_param_terreno.datos_terreno_linea
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol,
    num_linea,
    cod_ah,
    cod_excepcion,
    factor_excepcion,
    @factor_guia_terreno
) set
    factor_guia_terreno = nullif(@factor_guia_terreno, '');
commit;
