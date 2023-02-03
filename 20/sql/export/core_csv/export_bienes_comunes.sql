select 'comuna_predio_cnp',
       'manzana_predio_cnp',
       'num_predio_cnp',
       'manzana_bien_comun_1',
       'predio_bien_comun_1',
       'factor_prorrateo_1',
       'manzana_bien_comun_2',
       'predio_bien_comun_2',
       'factor_prorrateo_2'

 union all

select * from (

select 
           substr(base.rol_predio, 1, 5),
           substr(base.rol_predio, 6, 5),
           substr(base.rol_predio, 11, 5),
           substr(b1.rol_bien_comun, 6, 5),
           substr(b1.rol_bien_comun, 11, 5),
           lpad(cast(round(coalesce(b1.factor_prorrateo, 0) * 1000000) as char), 7, '0'),
           coalesce(substr(b2.rol_bien_comun, 6, 5), '     '),
           coalesce(substr(b2.rol_bien_comun, 11, 5), '     '),
           lpad(cast(round(coalesce(b2.factor_prorrateo, 0) * 1000000) as char), 7, '0')
  from (
select bc.id_proceso,
       bc.rol_predio,
       min(bc.rol_bien_comun) bc1,
       max(bc.rol_bien_comun) bc2
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.bien_comun bc
        on bc.id_proceso = sav.id

  -- para filtrar por comuna
  -- join avaluo20.predio p
  --       on p.id_proceso = bc.id_proceso
  --      and p.rol = bc.rol_predio 
  --      and p.tiene_bien_comun = 1
  --      and p.cod_comuna = '01101'

 group by bc.id_proceso,
       bc.rol_predio) base
  join avaluo20.bien_comun b1
        on b1.id_proceso = base.id_proceso
       and b1.rol_predio = base.rol_predio
       and b1.rol_bien_comun = base.bc1
  left join avaluo20.bien_comun b2
        on b2.id_proceso = base.id_proceso
       and b2.rol_predio = base.rol_predio
       and b2.rol_bien_comun = base.bc2
       and base.bc2 > base.bc1

 -- where sco.id = 334

 order by 1

) t

  into outfile 'export/BRTMPCARBC.csv' 
fields terminated by '|'
 lines terminated by '\n';
