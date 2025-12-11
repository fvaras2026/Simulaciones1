-- obsoleto, ahora usamos av30_alges.predios_5000
load data infile '/Users/Shared/result_final_vc_v3.csv'
into table av30_stage.predios_alges
character set latin1
fields terminated by ',' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    @rol,
    num_pisos,
    unidades_en_bc,
    vuc_alges,
    zona_norte,
    zona_centro,
    zona_sur,
    zona_austral,
    altura,
    calidad_dummy,
    calidad,
    mtrl_acero,
    mtrl_adobe,
    mtrl_albanileria,
    mtrl_hormigon,
    mtrl_madera,
    mtrl_prefabricado,
    cons_0_1979,
    cons_1980_1999,
    cons_2000_2009,
    cons_2010_,
    dest_bodega_hab,
    dest_comercio,
    dest_equipamiento,
    dest_estacionamiento,
    dest_habitacional,
    dest_oficina,
    dest_otros,
    dest_productivo,
    vc_alges,
    vc_simple,
    p1,
    p2
)
set rol = lpad(@rol, 15, '0');
