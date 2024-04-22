select 'rol_cnp',
       'tipo_linea',
       'num_linea',
       'clase_construccion',
       'calidad_construccion',
       'ano_construccion',
       'superficie',
       'frente',
       'fondo',
       'piso',
       'area_homogenea',
       'condicion_especial',
       'destino',
       'cod_factor_excepcional',
       'coef_corrector_comercial',
       'coef_depreciacion',
       'coef_guia_comercial',
       'coef_otros',
       'coef_altura',
       'coef_factor_excepcional',
       'coef_frente_fondo',
       'coef_guia_terreno',
       'coef_superficie',
       'coef_terreno',
       'valor_unitario',
       'avaluo'
 union all
select *
  from (
select l.rol,
       substr(l.tipo, 1, 1) tipo,
       l.num_linea,
       l.cod_clase,
       l.calidad,
       l.ano_construccion,
       l.superficie,
       coalesce(l.frente, ''),
       l.fondo,
       l.numero_piso,
       coalesce(l.cod_ah, ''),
       coalesce(l.cod_condicion, ''),
       coalesce(l.cod_destino, ''),
       coalesce(l.cod_excepcion, ''),
       l.factor_corrector_comercial,
       l.factor_depreciacion,
       l.factor_guia_comercial,
       l.factor_otros,
       l.factor_altura,
       l.factor_excepcion,
       l.factor_frente_fondo,
       l.factor_guia_terreno,
       l.factor_superficie,
       l.factor_terreno,
       case when l.tipo_terreno = 1 then ah.valor_uf else ca.valor_uf end valor_unitario,
       l.avaluo
  from reavaluo.simulacion s
  join reavaluo.sim_linea l
        on l.id_simulacion = s.id
  join reavaluo.sim_predio p
        on p.id_simulacion = s.id
       and p.rol = l.rol
  left join reavaluo.area_homogenea ah 
        on ah.id_simulacion = s.id 
       and l.tipo_terreno = 1
       and ah.cod_comuna = p.cod_comuna_actual
       and ah.cod_ah = l.cod_ah
  left join reavaluo.calidad ca
        on ca.id_simulacion = s.id 
       and l.tipo_construccion = 1
       and ca.cod_clase = l.cod_clase 
       and ca.calidad = l.calidad
 where s.id = 53
 order by 1, 2, 3
       ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/simlinpre2022.csv' 
  -- into outfile 'export/sim/simlinpre.csv' 
fields terminated by '|' 
 lines terminated by '\n';
