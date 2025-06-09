load data infile '/Users/Shared/propietario.csv'
into table av30_catastro.propietario
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(rol,
 propietario);

commit;
