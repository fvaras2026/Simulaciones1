load data infile '/Users/Shared/coef_construccion_ml.csv'
into table av30_param_construccion.coef_construccion_ml
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
       @id_param,
       clase,
       cls_calidad,
       cls_calidad_dummy,
       cls_dest_bodega_habitacional,
       cls_dest_comercio,
       cls_dest_equipamiento,
       cls_dest_estacionamiento,
       cls_dest_habitacional,
       cls_dest_oficina,
       cls_dest_productivo,
       cls_dest_otros,
       cls_zona_norte,
       cls_zona_centro,
       cls_zona_sur,
       cls_zona_austral,
       cls_cons_0_1979,
       cls_cons_1980_1999,
       cls_cons_2000_2009,
       cls_cons_2010_,
       cls_num_pisos,
       cls_unidades_en_bc,
       avl_intercepto,
       avl_calidad,
       avl_mtrl_acero,
       avl_mtrl_adobe,
       avl_mtrl_albanileria,
       avl_mtrl_hormigon,
       avl_mtrl_madera,
       avl_mtrl_prefabricado,
       avl_num_pisos,
       avl_unidades_en_bc
)
set id_param = ?;
