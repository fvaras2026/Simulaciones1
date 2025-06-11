truncate table av30_param_terreno.datos_terreno_predio;

load data infile '/Users/Shared/datos_terreno_predio.csv'
into table av30_param_terreno.datos_terreno_predio
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol,
    cod_ah,
    cod_excepcion,
    @factor_excepcion,
    @factor_guia_terreno
) set
    factor_excepcion = nullif(@factor_excepcion, ''),
    factor_guia_terreno = nullif(@factor_guia_terreno, '');
commit;
