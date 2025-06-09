truncate table av30_general.clase_definicion;

load data infile '/Users/Shared/clase_definicion.csv'
into table av30_general.clase_definicion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase, 
    @descripcion,
    tipo,
    unidad
)
set descripcion = nullif(trim(@descripcion), '');
commit;
