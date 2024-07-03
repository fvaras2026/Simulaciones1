select 'eac',
       'rol_cnp',
       'tipo',
       'padre',
       'destino',
       'vigencia_desde',
       'vigencia_hasta',
       'cod_ubicacion',
       'cod_exencion1',
       'cod_exencion2',
       'ano_exencion1',
       'ano_exencion2',
       'cod_grupo_comunal',
       'anulacion_sobretasa',
       'tipo_abandono',
       'inicio_sobretasa',
       'fin_sobretasa',
       'factor_exencion1',
       'factor_exencion2',
       'piso_maximo',
       'avaluo_lineas_terreno',
       'avaluo_lineas_construccion',
       'avaluo_global',
       'avaluo_total',
       'avaluo_exento'
 union all
select *
  from (
select pe.eac,
       p.rol rol_cnp,
       case pe.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           when 'CO' then 'copropiedad'
           when 'PA' then 'hijo'
           when 'BC' then 'bien comun'
           else ''
       end tipo,
       coalesce(pc.rol_predio, '') padre,
       coalesce(p.cod_destino, ' ') destino,
       coalesce(p.ano_vigencia_desde * 10 + 1, 0) vigencia_desde,
       coalesce(p.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       pe.cod_ubicacion,
       coalesce(p.cod_exencion1, ''),
       coalesce(p.cod_exencion2, ''),
       coalesce(p.ano_exencion1, ''),
       coalesce(p.ano_exencion2, ''),
       cgc.cod_grupo_comunal,
       coalesce(p.anulacion_sobretasa, '') anulacion_sobretasa,
       coalesce(p.tipo_abandono, '') tipo_abandono,
       coalesce(p.inicio_sobretasa, 0) inicio_sobretasa,
       coalesce(p.fin_sobretasa, 0) fin_sobretasa,
       p.factor_exencion1,
       p.factor_exencion2,
       p.piso_maximo,
       p.avaluo_lineas_terreno,
       p.avaluo_lineas_construccion,
       p.avaluo_global,
       p.avaluo_total,
       p.avaluo_exento
  from reavaluo.simulacion s
  join reavaluo.sim_predio p
        on p.id_simulacion = s.id
  join reavaluo.predio_eac pe 
        on pe.eac = '14'
       and pe.rol = p.rol
  left join reavaluo.comuna_grupo_comunal cgc
        on cgc.id_simulacion = s.id
       and cgc.cod_comuna = p.cod_comuna_actual
  left join reavaluo.grupo_comunal gco
        on gco.id_simulacion = s.id
       and gco.cod_grupo_comunal = cgc.cod_grupo_comunal
  left join reavaluo.predio_compuesto pc 
        on pc.eac = pe.eac
       and pc.rol_parte = p.rol
 where s.id = 53
 order by 1, 2
       ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/simpreeac2022.csv' 
  -- into outfile 'export/sim/simlinpre.csv' 
fields terminated by '|' 
 lines terminated by '\n';
