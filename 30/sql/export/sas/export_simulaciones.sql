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
select -- p.id as id_simulacion,
       354 as id_simulacion,
       s.simulacion,
       s.eac,
       s.descripcion as nombre_simulacion,
       ta.avaluo1,
       ta.tasa1,
       coalesce(ta.avaluo2, '') as avaluo2,
       coalesce(ta.tasa2, '') as tasa2,
       pp.factor_terreno as ajuste_terreno,
       pp.factor_construccion as ajuste_construccion,
       -- TODO: revisar actualizacion beneficio casa patronal!
       coalesce(round(pp.beneficio_casa_patronal * coalesce(ipc_benef_c_p.factor_actualizacion, 1)), '') as beneficio_casa_patronal,
       eac.ano as ano_eac,
       coalesce(ipc_eac_sim.moneda1_nombre, av30_general.nombre_moneda(eac.moneda)) moneda_eac,
       coalesce(ipc_eac_sim.moneda2_nombre, av30_general.nombre_moneda(pp.moneda_simulacion)) moneda_simulacion,
       coalesce(ipc_eac_sim.factor_actualizacion, 1.000000) as ipc_eac_simulacion,
       1 as activo,
       t.num_predios,
       t.avaluo_vigente,
       t.avaluo_simulacion,
       t.cuota_comparacion,
       t.cuota_1,
       t.cuota_2
  from avaluo30.v_proceso_export s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_param_giro.tasas ta
        on ta.id_proceso = s.id 
       and ta.cod_comuna = '01101' -- comuna cualquiera, no exenta
       and ta.cod_destino = 'P'    -- destino cualquiera
  left join av30_general.cambio_moneda ipc_eac_sim
        on ipc_eac_sim.moneda1 = eac.moneda
       and ipc_eac_sim.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_benef_c_p
        on ipc_benef_c_p.moneda1 = pp.moneda_beneficio_casa_patronal
       and ipc_benef_c_p.moneda2 = pp.moneda_simulacion
  join (select s.id as id_simulacion,
               count(*) num_predios,
               sum(round(coalesce(ipc_sim.factor_actualizacion, 1) * round(coalesce(ipc_cat.factor_actualizacion, 1) * p.avaluo))) avaluo_vigente,
               sum(round(coalesce(ipc_sim.factor_actualizacion, 1) * a.avaluo)) avaluo_simulacion,
               sum(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end) cuota_comparacion,
               sum(case when coalesce(cs1.es_futuro, 0) = 0 then cs1.total else 0 end) cuota_1,
               sum(case when coalesce(cs2.es_futuro, 0) = 0 then cs2.total else 0 end) cuota_2
          from avaluo30.v_proceso_export s
          -- join avaluo30.v_proceso_param p
          --       on p.id = s.id
          join av30_proceso.eac eac
                on eac.eac = s.eac
          join av30_proceso.param_proceso pp
                on pp.id = s.id_param_proceso
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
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
               and ipc_sim.moneda2 = pp.moneda_simulacion
        group by 1) t
        on t.id_simulacion = s.id
 order by s.simulacion
 ) x
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/simulaciones.csv' 
  -- into outfile 'export/sas/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
