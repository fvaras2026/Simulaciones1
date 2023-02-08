truncate table avaluo20.eac;

load data infile 'import/general/eac.csv'
into table avaluo20.eac
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    eac, 
    serie,
    ano,
    @descripcion,
    @moneda
)
set descripcion = nullif(trim(@descripcion), ''),
    moneda = nullif(trim(@moneda), '');
commit;
