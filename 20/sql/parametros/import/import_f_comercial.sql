delete 
  from avaluo20.factor_comercial
 where id_proceso = -1;

load data infile 'import/param/factor_comercial.csv'
into table avaluo20.factor_comercial
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @cod_comuna,
    @manzana,
    @rol,
    @num_linea,
    @factor_guia,
    @factor_corrector
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    manzana = nullif(trim(@manzana), ''),
    rol = nullif(trim(@rol), ''),
    num_linea = nullif(trim(@num_linea), ''),
    factor_guia = nullif(trim(@factor_guia), ''),
    factor_corrector = nullif(trim(@factor_corrector), '')
;
commit;
