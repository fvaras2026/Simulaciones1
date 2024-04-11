select 'id_simulacion',
       'simulacion',
       'eac',
       'nombre_simulacion',
       'avaluo1',
       'tasa1',
       'avaluo2',
       'tasa2',
       'ajuste_terreno',
       'ajuste_construccion',
       'beneficio_casa_patronal',
       'ano_eac',
       'moneda_eac',
       'moneda_simulacion',
       'ipc_eac_simulacion',
       'activo',
       'num_predios',
       'avaluo_vigente',
       'avaluo_simulacion',
       'cuota_comparacion',
       'cuota_1',
       'cuota_2'
 union all
select *
  from (
select p.id as id_simulacion,
       p.simulacion,
       p.eac,
       p.descripcion as nombre_simulacion,
       p.avaluo1,
       p.tasa1,
       coalesce(p.avaluo2, '') as avaluo2,
       coalesce(p.tasa2, '') as tasa2,
       p.ajuste_terreno,
       p.ajuste_construccion,
       -- TODO: revisar actualizacion beneficio casa patronal!
       round(p.beneficio_casa_patronal * coalesce(ipc_benef_c_p.factor_actualizacion, 1)) as beneficio_casa_patronal,
       p.ano_eac,
       p.moneda_eac,
       p.moneda_simulacion,
       p.ipc_eac_simulacion,
       1 as activo,
       t.num_predios,
       t.avaluo_vigente,
       t.avaluo_simulacion,
       t.cuota_comparacion,
       t.cuota_1,
       t.cuota_2
  from avaluo30.v_proceso_export s
  join avaluo30.v_proceso_param p
        on p.id = s.id
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  left join av30_general.cambio_moneda ipc_benef_c_p
        on ipc_benef_c_p.moneda1 = case when pp.id is null then s.moneda_construccion else pp.moneda_beneficio_casa_patronal end
       and ipc_benef_c_p.moneda2 = case when pp.id is null then s.moneda_simulacion else pp.moneda_simulacion end
  join (select p.id as id_simulacion,
               count(*) num_predios,
               sum(round(coalesce(ipc_sim.factor_actualizacion, 1) * round(coalesce(ipc_cat.factor_actualizacion, 1) * p.avaluo))) avaluo_vigente,
               sum(round(coalesce(ipc_sim.factor_actualizacion, 1) * a.avaluo)) avaluo_simulacion,
               sum(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end) cuota_comparacion,
               sum(case when coalesce(cs1.es_futuro, 0) = 0 then cs1.total else 0 end) cuota_1,
               sum(case when coalesce(cs2.es_futuro, 0) = 0 then cs2.total else 0 end) cuota_2
          from avaluo30.v_proceso_export s
          join avaluo30.v_proceso_param p
                on p.id = s.id
          join av30_proceso.eac
                on eac.eac = s.eac
          join av30_catastro.y_predio p
                on p.id_proceso = s.id_catastro
               and p.ano_vigencia_desde < eac.ano -- vigente (no futuro)
               and p.tipo not in ('PA', 'BC') 
          join av30_proceso.eac eab -- eac base (origen)
                on eab.eac = p.eac_base
          join av30_simulacion.predio_avaluo a
                on a.id_proceso = s.id_avaluo
               and a.rol = p.rol
          left join av30_simulacion.cuota_base cbs
                on cbs.id_proceso = s.id
               and cbs.rol = p.rol
          left join av30_simulacion.cuota_semestral cs1
                on cs1.id_proceso = s.id
               and cs1.rol = p.rol
               and cs1.cuota = 1
               and coalesce(cs1.es_futuro, 0) = 0
          left join av30_simulacion.cuota_semestral cs2
                on cs2.id_proceso = s.id
               and cs2.rol = p.rol
               and cs2.cuota = 2
               and coalesce(cs2.es_futuro, 0) = 0
          left join av30_general.cambio_moneda ipc_cat -- cambio moneda desde eac base a eac
                on ipc_cat.moneda1 = eab.moneda
               and ipc_cat.moneda2 = eac.moneda
          left join av30_general.cambio_moneda ipc_sim
                on ipc_sim.moneda1 = eac.moneda
               and ipc_sim.moneda2 = coalesce(p.moneda_simulacion, s.moneda_simulacion)
        group by 1) t
        on t.id_simulacion = s.id
 order by p.simulacion
 ) x
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/simulaciones.csv' 
  -- into outfile 'export/sas/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
