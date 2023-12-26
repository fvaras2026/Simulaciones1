select 'eac',
       'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac_bc',
       'comuna_cnp_bc',
       'manzana_cnp_bc',
       'predio_cnp_bc',
       'rol_cnp_bc',
       'pos',
       'factor_prorrateo'
 union all
select *
  from (
select s.eac,
       p.cod_comuna_cnp comuna,
       p.manzana_cnp manzana,
       p.num_predio_cnp predio,
       s.eac eac_bc,
       pb.cod_comuna_cnp comuna_bc,
       pb.manzana_cnp manzana_bc,
       pb.num_predio_cnp predio_bc,
       pb.rol rol_bc,
       1 as posicion, -- TODO: numerar los bienes comunes en av30_catastro.predio!
       bc.factor_prorrateo
  from avaluo30.v_ultima_simulacion s
  join av30_catastro.bien_comun bc
        on bc.id_proceso = s.id_catastro
  join av30_catastro.predio p
        on p.id_proceso = bc.id_proceso
       and p.rol = bc.rol_predio 
       and p.tiene_bien_comun = 1 -- ojo con la condicion, hay que setear tiene_bien_comun!
  join av30_catastro.predio pb
        on pb.id_proceso = bc.id_proceso
       and pb.rol = bc.rol_bien_comun
       and pb.tipo = 'BC'
 order by
       p.rol,
       pb.rol
       ) t
 -- where sco.id = 334
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/maebcm.csv' 
  -- into outfile 'export/sim/maebcm.csv' 
fields terminated by '|' 
 lines terminated by '\n';
