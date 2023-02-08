delete 
  from avaluo20.area_homogenea
 where id_proceso = -1;

load data infile 'import/param/area_homogenea.csv'
into table avaluo20.area_homogenea
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    cod_ah,
    nombre_ah,
    factor,
    superficie_maxima,
    valor_uf    
);
commit;
