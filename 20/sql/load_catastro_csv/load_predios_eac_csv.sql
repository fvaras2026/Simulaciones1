use avaluo20_stage;

truncate table stg_predio_eac;

-- load data infile 'import/ROLES_CON_EAC.csv'
load data infile 'import/catastro/ROLES_CON_EAC.csv'
into table stg_predio_eac
character set latin1
fields terminated by '|'
lines terminated by '\n'
ignore 1 rows
(comuna,
 manzana,
 predio,
 eac);

commit;
