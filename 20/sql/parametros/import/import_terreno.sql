delete 
  from avaluo20.datos_linea_terreno
 where id_proceso = -1;

load data infile 'import/param/datos_linea_terreno.csv'
into table avaluo20.datos_linea_terreno
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @cod_comuna,
    @manzana,
    @rol,
    @num_linea,
    @cod_ah,
    @factor_guia_terreno,
    @factor_excepcion,
    @cod_excepcion
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    manzana = nullif(trim(@manzana), ''),
    rol = nullif(trim(@rol), ''),
    num_linea = nullif(trim(@num_linea), ''),
    cod_ah = nullif(trim(@cod_ah), ''),
    factor_guia_terreno = nullif(trim(@factor_guia_terreno), ''),
    factor_excepcion = nullif(trim(@factor_excepcion), ''),
    cod_excepcion = nullif(trim(@cod_excepcion), '');
commit;
