select 'comuna',
       'cod_comuna',
       'manzana',
       'predio',
       'tipo',
       'tiene_bien_comun',
       'ubicacion_vigente',
       'ubicacion_nueva',
       'anulacion_sobretasa'
union all
select * from (
select c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.tipo,
       p.tiene_bien_comun,
       p.cod_ubicacion,
       coalesce(u.cod_ubicacion, ''),
       p.anulacion_sobretasa
  from v_ultima_simulacion s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro 
       and  ((coalesce(p.anulacion_sobretasa, '_') like '%T%' or
                 coalesce(p.anulacion_sobretasa, '_') like '%U%'
                ) 
                and (p.tipo = 'BC' or coalesce(p.tiene_bien_comun, 0) = 1)
               ) 
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_param_predio.sne sne
        on sne.id_proceso = -1
       and sne.rol = p.rol
       and sne.aplica_reavaluo = 1
  left join av30_param_giro.sin_sobretasa n
        on n.id_proceso = -1
       and n.rol = p.rol_actual
  left join av30_param_predio.ubicacion u 
        on u.id_proceso = -1
       and u.rol = p.rol
 where n.rol is null
 order by 1, 3, 4) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/sobretasa_anulacion.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select 'comuna',
       'cod_comuna',
       'manzana',
       'predio',
       'tipo',
       'ubicacion_vigente',
       'ubicacion_nueva',
       'tipo_abandono',
       'fin_periodo'
union all
select * from (
select c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.tipo,
       p.cod_ubicacion,
       coalesce(u.cod_ubicacion, ''),
       p.tipo_abandono,
       p.fin_periodo
  from v_ultima_simulacion s
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro 
       and ((coalesce(p.tipo_abandono, '_') like '%F%' or
                 coalesce(p.tipo_abandono, '_') like '%S%'
                ) 
                and (coalesce(p.fin_periodo, 0) = 0 or p.fin_periodo >= e.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
               )
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_param_predio.sne sne
        on sne.id_proceso = -1
       and sne.rol = p.rol
       and sne.aplica_reavaluo = 1
  left join av30_param_giro.sin_sobretasa n
        on n.id_proceso = -1
       and n.rol = p.rol_actual
  left join av30_param_predio.ubicacion u 
        on u.id_proceso = -1
       and u.rol = p.rol
 where n.rol is null
 order by 1, 3, 4 ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/sobretasa_abandono.csv' 
fields terminated by ';' 
 lines terminated by '\n';
