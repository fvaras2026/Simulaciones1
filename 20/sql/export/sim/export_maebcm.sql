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
       case when p.rol_bc_1 = pb.rol then 1 else 2 end posicion,
       bc.factor_prorrateo
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso s -- proceso avaluo
        on s.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.bien_comun bc
        on bc.id_proceso = s.id
  join avaluo20.predio p
        on p.id_proceso = bc.id_proceso
       and p.rol = bc.rol_predio 
       and p.tiene_bien_comun = 1
  join avaluo20.predio pb
        on pb.id_proceso = bc.id_proceso
       and pb.rol = bc.rol_bien_comun
       and pb.tipo = 'BC'
 order by
       p.rol,
       pb.rol
       ) t
       
 -- where sco.id = 334
  into outfile 'export/maebcm.csv' 
fields terminated by '|' 
 lines terminated by '\n';
