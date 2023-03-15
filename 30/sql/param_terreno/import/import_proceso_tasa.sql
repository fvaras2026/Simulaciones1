delete 
  from avaluo30.proceso_tasa
 where id_proceso = -1;

load data infile 'import/param/proceso_tasa.csv'
into table avaluo30.proceso_tasa
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    es_final,
    @cod_comuna,
    @cod_destino,
    desde_avaluo,
    @hasta_avaluo,
    tasa,
    @descripcion
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    cod_destino = nullif(trim(@cod_destino), ''),
    hasta_avaluo = nullif(trim(@hasta_avaluo), ''),
    descripcion = nullif(trim(@descripcion), '');
commit;
