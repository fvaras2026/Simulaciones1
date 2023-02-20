delete 
  from avaluo30.calidad_pesos
 where id_proceso = -1;

load data infile 'import/param/calidad_pesos.csv'
into table avaluo30.calidad_pesos
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    @eac,
    @semestre,
    cod_clase,
    calidad,
    valor_pesos,
    @descripcion
)
set eac = nullif(trim(@eac), ''),
    semestre = nullif(trim(@semestre), ''),
    descripcion = nullif(trim(@descripcion), '');
commit;
