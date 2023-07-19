load data infile 'import/qa/conjunto_predios.csv'
into table avaluo30.conjunto_predios
character set utf8
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(
    @fila,
    comuna_cnp, 
    manzana_cnp, 
    predio_cnp
);

commit;
