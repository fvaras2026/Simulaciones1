load data infile 'import/catastro/bien_comun.csv'
into table avaluo20.bien_comun
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    id_proceso, 
    rol_predio,
    rol_bien_comun,
    factor_prorrateo
);

commit;
