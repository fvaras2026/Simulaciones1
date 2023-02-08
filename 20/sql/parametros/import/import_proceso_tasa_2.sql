delete 
  from avaluo20.proceso_tasa_2
 where id_proceso = -1;

load data infile 'import/param/proceso_tasa_2.csv'
into table avaluo20.proceso_tasa_2
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    es_final,
    @cod_comuna,
    @cod_destino,
    avaluo1,
    tasa1,
    @avaluo2,
    @tasa2,
    @descripcion
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    cod_destino = nullif(trim(@cod_destino), ''),
    avaluo2 = nullif(trim(@avaluo2), ''),
    tasa2 = nullif(trim(@tasa2), ''),
    descripcion = nullif(trim(@descripcion), '');
commit;
