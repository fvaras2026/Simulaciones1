select 'id_proceso',
       'simulacion',
       'rol_cnp',
       'vigencia_futura',
       'tipo',
       'num_linea',
       'cod_comuna',
       'comuna',
       'sector',
       'clase',
       'superficie',
       'valor_unitario',
       'avaluo',
       'ipc_hasta_eac'
 union all
select s.id,
       s.simulacion,
       p.rol as rol_cnp,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end vigencia_futura,
       l.tipo,
       l.num_linea,
       p.cod_comuna,
       cmn.nombre as comuna,
       l.sector,
       coalesce(l.cod_clase, '') as clase,
       coalesce(a.superficie, l.superficie, '') as superficie,
       round(lt.valor_unitario * s.factor_construccion) as valor_unitario,
       coalesce(a.avaluo, '') as avaluo,
       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea
  join av30_proceso.eac eab -- eac anterior
        on eab.eac = p.eac_base
  left join av30_simulacion.linea_terreno lt
        on l.tipo_terreno = 1
       and lt.id_proceso = s.id_avaluo
       and lt.rol = l.rol
       and lt.num_linea = l.num_linea
  left join av30_general.comuna cmn 
        on cmn.codigo = p.cod_comuna
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.simulacion = 0
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/lineas_muestras.csv' 
  into outfile 'export/sas/lineas_muestras.csv' 
fields -- optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
