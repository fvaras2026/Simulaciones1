load data infile '/Users/Shared/direccion.csv'
into table av30_catastro.direccion
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(rol,
 direccion);

commit;
