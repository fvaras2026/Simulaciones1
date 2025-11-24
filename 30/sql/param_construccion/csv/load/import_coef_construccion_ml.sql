load data infile '/Users/Shared/coef_clasificacion_construccion_ml.csv'
into table av30_stage.coef_clasificacion_construccion_ml
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    variable, 
    valor_modelo1,
    valor_modelo2
);

load data infile '/Users/Shared/coef_valorizacion_construccion_ml.csv'
into table av30_stage.coef_valorizacion_construccion_ml
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    variable, 
    valor_modelo1,
    valor_modelo2
);

insert into av30_param_construccion.coef_construccion_ml (
       id_param,
       clase,
       cls_calidad,
       cls_calidad_dummy,
       cls_dest_bodega_habitacional,
       cls_dest_comercio,
       cls_dest_equipamiento,
       cls_dest_estacionamiento,
       cls_dest_habitacional,
       cls_dest_oficina,
       cls_dest_otros,
       cls_dest_productivo,
       cls_zona_austral,
       cls_zona_centro,
       cls_zona_norte,
       cls_zona_sur,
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
select pc.id,
       '1',
       cls_calidad.valor_modelo1,
       cls_calidad_dummy.valor_modelo1,
       cls_dest_bodega_habitacional.valor_modelo1,
       cls_dest_comercio.valor_modelo1,
       cls_dest_equipamiento.valor_modelo1,
       cls_dest_estacionamiento.valor_modelo1,
       cls_dest_habitacional.valor_modelo1,
       cls_dest_oficina.valor_modelo1,
       cls_dest_otros.valor_modelo1,
       cls_dest_productivo.valor_modelo1,
       cls_zona_austral.valor_modelo1,
       cls_zona_centro.valor_modelo1,
       cls_zona_norte.valor_modelo1,
       cls_zona_sur.valor_modelo1,
       cls_cons_0_1979.valor_modelo1,
       cls_cons_1980_1999.valor_modelo1,
       cls_cons_2000_2009.valor_modelo1,
       cls_cons_2010_.valor_modelo1,
       cls_num_pisos.valor_modelo1,
       cls_unidades_en_bc.valor_modelo1,
       avl_intercepto.valor_modelo1,
       avl_calidad.valor_modelo1,
       avl_mtrl_acero.valor_modelo1,
       avl_mtrl_adobe.valor_modelo1,
       avl_mtrl_albanileria.valor_modelo1,
       avl_mtrl_hormigon.valor_modelo1,
       avl_mtrl_madera.valor_modelo1,
       avl_mtrl_prefabricado.valor_modelo1,
       avl_num_pisos.valor_modelo1,
       avl_unidades_en_bc.valor_modelo1
  from av30_proceso.param_compuesto pc
  join av30_stage.coef_clasificacion_construccion_ml cls_calidad
        on cls_calidad.variable = 'cls_calidad'
  join av30_stage.coef_clasificacion_construccion_ml cls_calidad_dummy
        on cls_calidad_dummy.variable = 'cls_calidad_dummy'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_bodega_habitacional
        on cls_dest_bodega_habitacional.variable = 'cls_dest_bodega_habitacional'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_comercio
        on cls_dest_comercio.variable = 'cls_dest_comercio'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_equipamiento
        on cls_dest_equipamiento.variable = 'cls_dest_equipamiento'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_estacionamiento
        on cls_dest_estacionamiento.variable = 'cls_dest_estacionamiento'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_habitacional
        on cls_dest_habitacional.variable = 'cls_dest_habitacional'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_oficina
        on cls_dest_oficina.variable = 'cls_dest_oficina'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_otros
        on cls_dest_otros.variable = 'cls_dest_otros'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_productivo
        on cls_dest_productivo.variable = 'cls_dest_productivo'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_austral
        on cls_zona_austral.variable = 'cls_zona_austral'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_centro
        on cls_zona_centro.variable = 'cls_zona_centro'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_norte
        on cls_zona_norte.variable = 'cls_zona_norte'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_sur
        on cls_zona_sur.variable = 'cls_zona_sur'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_0_1979
        on cls_cons_0_1979.variable = 'cls_cons_0_1979'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_1980_1999
        on cls_cons_1980_1999.variable = 'cls_cons_1980_1999'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_2000_2009
        on cls_cons_2000_2009.variable = 'cls_cons_2000_2009'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_2010_
        on cls_cons_2010_.variable = 'cls_cons_2010_'
  join av30_stage.coef_clasificacion_construccion_ml cls_num_pisos
        on cls_num_pisos.variable = 'cls_num_pisos'
  join av30_stage.coef_clasificacion_construccion_ml cls_unidades_en_bc
        on cls_unidades_en_bc.variable = 'cls_unidades_en_bc'
  join av30_stage.coef_valorizacion_construccion_ml avl_intercepto
        on avl_intercepto.variable = 'avl_intercepto'
  join av30_stage.coef_valorizacion_construccion_ml avl_calidad
        on avl_calidad.variable = 'avl_calidad'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_acero
        on avl_mtrl_acero.variable = 'avl_mtrl_acero'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_adobe
        on avl_mtrl_adobe.variable = 'avl_mtrl_adobe'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_albanileria
        on avl_mtrl_albanileria.variable = 'avl_mtrl_albanileria'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_hormigon
        on avl_mtrl_hormigon.variable = 'avl_mtrl_hormigon'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_madera
        on avl_mtrl_madera.variable = 'avl_mtrl_madera'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_prefabricado
        on avl_mtrl_prefabricado.variable = 'avl_mtrl_prefabricado'
  join av30_stage.coef_valorizacion_construccion_ml avl_num_pisos
        on avl_num_pisos.variable = 'avl_num_pisos'
  join av30_stage.coef_valorizacion_construccion_ml avl_unidades_en_bc
        on avl_unidades_en_bc.variable = 'avl_unidades_en_bc'
 where pc.eac = '19'
   and pc.nombre = 'coef_construccion_ml'
   and pc.activo = 1;

insert into av30_param_construccion.coef_construccion_ml (
       id_param,
       clase,
       cls_calidad,
       cls_calidad_dummy,
       cls_dest_bodega_habitacional,
       cls_dest_comercio,
       cls_dest_equipamiento,
       cls_dest_estacionamiento,
       cls_dest_habitacional,
       cls_dest_oficina,
       cls_dest_otros,
       cls_dest_productivo,
       cls_zona_austral,
       cls_zona_centro,
       cls_zona_norte,
       cls_zona_sur,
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
select pc.id,
       '2',
       cls_calidad.valor_modelo2,
       cls_calidad_dummy.valor_modelo2,
       cls_dest_bodega_habitacional.valor_modelo2,
       cls_dest_comercio.valor_modelo2,
       cls_dest_equipamiento.valor_modelo2,
       cls_dest_estacionamiento.valor_modelo2,
       cls_dest_habitacional.valor_modelo2,
       cls_dest_oficina.valor_modelo2,
       cls_dest_otros.valor_modelo2,
       cls_dest_productivo.valor_modelo2,
       cls_zona_austral.valor_modelo2,
       cls_zona_centro.valor_modelo2,
       cls_zona_norte.valor_modelo2,
       cls_zona_sur.valor_modelo2,
       cls_cons_0_1979.valor_modelo2,
       cls_cons_1980_1999.valor_modelo2,
       cls_cons_2000_2009.valor_modelo2,
       cls_cons_2010_.valor_modelo2,
       cls_num_pisos.valor_modelo2,
       cls_unidades_en_bc.valor_modelo2,
       avl_intercepto.valor_modelo2,
       avl_calidad.valor_modelo2,
       avl_mtrl_acero.valor_modelo2,
       avl_mtrl_adobe.valor_modelo2,
       avl_mtrl_albanileria.valor_modelo2,
       avl_mtrl_hormigon.valor_modelo2,
       avl_mtrl_madera.valor_modelo2,
       avl_mtrl_prefabricado.valor_modelo2,
       avl_num_pisos.valor_modelo2,
       avl_unidades_en_bc.valor_modelo2
  from av30_proceso.param_compuesto pc
  join av30_stage.coef_clasificacion_construccion_ml cls_calidad
        on cls_calidad.variable = 'cls_calidad'
  join av30_stage.coef_clasificacion_construccion_ml cls_calidad_dummy
        on cls_calidad_dummy.variable = 'cls_calidad_dummy'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_bodega_habitacional
        on cls_dest_bodega_habitacional.variable = 'cls_dest_bodega_habitacional'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_comercio
        on cls_dest_comercio.variable = 'cls_dest_comercio'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_equipamiento
        on cls_dest_equipamiento.variable = 'cls_dest_equipamiento'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_estacionamiento
        on cls_dest_estacionamiento.variable = 'cls_dest_estacionamiento'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_habitacional
        on cls_dest_habitacional.variable = 'cls_dest_habitacional'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_oficina
        on cls_dest_oficina.variable = 'cls_dest_oficina'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_otros
        on cls_dest_otros.variable = 'cls_dest_otros'
  join av30_stage.coef_clasificacion_construccion_ml cls_dest_productivo
        on cls_dest_productivo.variable = 'cls_dest_productivo'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_austral
        on cls_zona_austral.variable = 'cls_zona_austral'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_centro
        on cls_zona_centro.variable = 'cls_zona_centro'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_norte
        on cls_zona_norte.variable = 'cls_zona_norte'
  join av30_stage.coef_clasificacion_construccion_ml cls_zona_sur
        on cls_zona_sur.variable = 'cls_zona_sur'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_0_1979
        on cls_cons_0_1979.variable = 'cls_cons_0_1979'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_1980_1999
        on cls_cons_1980_1999.variable = 'cls_cons_1980_1999'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_2000_2009
        on cls_cons_2000_2009.variable = 'cls_cons_2000_2009'
  join av30_stage.coef_clasificacion_construccion_ml cls_cons_2010_
        on cls_cons_2010_.variable = 'cls_cons_2010_'
  join av30_stage.coef_clasificacion_construccion_ml cls_num_pisos
        on cls_num_pisos.variable = 'cls_num_pisos'
  join av30_stage.coef_clasificacion_construccion_ml cls_unidades_en_bc
        on cls_unidades_en_bc.variable = 'cls_unidades_en_bc'
  join av30_stage.coef_valorizacion_construccion_ml avl_intercepto
        on avl_intercepto.variable = 'avl_intercepto'
  join av30_stage.coef_valorizacion_construccion_ml avl_calidad
        on avl_calidad.variable = 'avl_calidad'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_acero
        on avl_mtrl_acero.variable = 'avl_mtrl_acero'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_adobe
        on avl_mtrl_adobe.variable = 'avl_mtrl_adobe'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_albanileria
        on avl_mtrl_albanileria.variable = 'avl_mtrl_albanileria'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_hormigon
        on avl_mtrl_hormigon.variable = 'avl_mtrl_hormigon'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_madera
        on avl_mtrl_madera.variable = 'avl_mtrl_madera'
  join av30_stage.coef_valorizacion_construccion_ml avl_mtrl_prefabricado
        on avl_mtrl_prefabricado.variable = 'avl_mtrl_prefabricado'
  join av30_stage.coef_valorizacion_construccion_ml avl_num_pisos
        on avl_num_pisos.variable = 'avl_num_pisos'
  join av30_stage.coef_valorizacion_construccion_ml avl_unidades_en_bc
        on avl_unidades_en_bc.variable = 'avl_unidades_en_bc'
 where pc.eac = '19'
   and pc.nombre = 'coef_construccion_ml'
   and pc.activo = 1;
