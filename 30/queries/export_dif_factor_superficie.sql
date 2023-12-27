select p.cod_comuna comuna,
       p.manzana,
       p.num_predio predio,
       l.num_linea,
       l.cod_ah area_homogenea,
       l.factor_superficie factor_superficie_vigente,
       lt.factor_superficie factor_superficie_simulacion
  from v_ultima_simulacion_sne s
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro 
       and p.eac_base = '15'
       -- and p.num_predio < '70000'
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol 
       and lt.num_linea = l.num_linea
       and lt.factor_superficie <> l.factor_superficie
 order by 1, 2
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/dif_factor_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';