-- resumen simulaciones
select -- s.simulacion,
       -- e.eac_negocio,
       -- s.descripcion,
       -- case when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_simulacion,
       -- case when pp.ano_depreciacion is not null then pp.ano_depreciacion when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_depreciacion,
       -- pp.factor_terreno,
       -- pp.factor_construccion,
       count(*),
       sum(round(p.avaluo_terreno * ipcc.factor_actualizacion)) avaluo_terreno_vigente,
       sum(round(p.avaluo_construccion * ipcc.factor_actualizacion)) avaluo_construccion_vigente,
       sum(round(p.avaluo * ipcc.factor_actualizacion)) avaluo_vigente,
       sum(round(p.avaluo_exento_dw * ipcc.factor_actualizacion / coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_vigente,
       sum(round(c.total / coalesce(ipcc.factor_actualizacion, 1))) cuota1_vigente,
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion),
       sum(a.avaluo_bienes_comunes),
       sum(a.avaluo_global),
       sum(a.avaluo),
       sum(ae.avaluo_exento),
       sum(sag.cuota_semestral) cuota_sag,
       sum(cs.neta) cuota1_neta,
       sum(cs.sobretasa) cuota1_sobretasa,
       sum(cs.adicional) cuota1_adicional,
       sum(cs.total) cuota1_total
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro
  join av30_proceso.eac e 
        on e.eac = s.eac
  join av30_proceso.eac eb 
        on eb.eac = e.eac_base
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < e.ano
       -- and p.cod_comuna = '01101'
  join av30_simulacion.predio ps 
        on ps.id_proceso = s.id_avaluo 
       and ps.rol = p.rol
       -- and ps.es_futuro = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento ae
        on ae.id_proceso = s.id_avaluo 
       and ae.rol = p.rol
  left join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id_avaluo 
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
       and cs.rol = p.rol
       and cs.cuota = c.num_cuota
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
 where s.eac = '19'
   and s.simulacion = 23
 order by s.simulacion;

-- resumen por DR
select -- s.simulacion,
       -- e.eac_negocio,
       -- s.descripcion,
       -- case when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_simulacion,
       -- case when pp.ano_depreciacion is not null then pp.ano_depreciacion when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_depreciacion,
       -- pp.factor_terreno,
       -- pp.factor_construccion,
       cmn.cod_direccion_regional,
       count(*),
       sum(round(p.avaluo_terreno * ipcc.factor_actualizacion)) avaluo_terreno_vigente,
       sum(round(p.avaluo_construccion * ipcc.factor_actualizacion)) avaluo_construccion_vigente,
       sum(round(p.avaluo * ipcc.factor_actualizacion)) avaluo_vigente,
       sum(round(p.avaluo_exento_dw * ipcc.factor_actualizacion / coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_vigente,
       sum(round(c.total / coalesce(ipcc.factor_actualizacion, 1))) cuota1_vigente,
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion),
       sum(a.avaluo_bienes_comunes),
       sum(a.avaluo_global),
       sum(a.avaluo),
       sum(ae.avaluo_exento),
       sum(sag.cuota_semestral) cuota_sag,
       sum(cs.neta) cuota1_neta,
       sum(cs.sobretasa) cuota1_sobretasa,
       sum(cs.adicional) cuota1_adicional,
       sum(cs.total) cuota1_total
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro
  join av30_proceso.eac e 
        on e.eac = s.eac
  join av30_proceso.eac eb 
        on eb.eac = e.eac_base
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < e.ano
       -- and p.cod_comuna = '01101'
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  join av30_simulacion.predio ps 
        on ps.id_proceso = s.id_avaluo 
       and ps.rol = p.rol
       -- and ps.es_futuro = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento ae
        on ae.id_proceso = s.id_avaluo 
       and ae.rol = p.rol
  left join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id_avaluo 
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
       and cs.rol = p.rol
       and cs.cuota = c.num_cuota
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
 where s.eac = '19'
   and s.simulacion = 23
 group by 1
 order by 1;

-- resumen simulaciones, moneda EAC (2022/1), version actual
select s.simulacion,
       e.eac_negocio,
       s.descripcion,
       case when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_simulacion,
       case when pp.ano_depreciacion is not null then pp.ano_depreciacion when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_depreciacion,
       pp.factor_terreno,
       pp.factor_construccion,
       count(*),
       sum(p.avaluo_terreno),
       sum(p.avaluo_construccion),
       sum(p.avaluo),
       sum(round(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_ajustado,
       sum(round(c.total / coalesce(ipcc.factor_actualizacion, 1))) cuota1_vigente,
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion),
       sum(a.avaluo_bienes_comunes),
       sum(a.avaluo_global),
       sum(a.avaluo),
       sum(ae.avaluo_exento),
       sum(sag.cuota_semestral) cuota_sag,
       sum(cs.neta) cuota1_neta,
       sum(cs.sobretasa) cuota1_sobretasa,
       sum(cs.adicional) cuota1_adicional,
       sum(cs.total) cuota1_total
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro
  join av30_proceso.eac e 
        on e.eac = s.eac
  join av30_proceso.eac eb 
        on eb.eac = e.eac_base
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < e.ano
       -- and p.cod_comuna = '01101'
  join av30_simulacion.predio ps 
        on ps.id_proceso = s.id_avaluo 
       and ps.rol = p.rol
       -- and ps.es_futuro = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento ae
        on ae.id_proceso = s.id_avaluo 
       and ae.rol = p.rol
  left join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id_avaluo 
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
       and cs.rol = p.rol
       and cs.cuota = c.num_cuota
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
 where s.eac = '19'
   and s.simulacion = 0
 group by 1, 2, 3, 4, 5, 6, 7
 order by s.simulacion;

-- version anterior
select s.simulacion,
       e.eac_negocio,
       s.descripcion,
       case when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_simulacion,
       case when pp.ano_depreciacion is not null then pp.ano_depreciacion when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_depreciacion,
       pp.factor_terreno,
       pp.factor_construccion,
       count(*),
       sum(p.avaluo_terreno),
       sum(p.avaluo_construccion),
       sum(p.avaluo),
       sum(round(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_ajustado,
       sum(round(c.total / coalesce(ipcc.factor_actualizacion, 1))) cuota1_vigente,
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion),
       sum(a.avaluo_bienes_comunes),
       sum(a.avaluo_global),
       sum(a.avaluo),
       sum(ae.avaluo_exento),
       sum(cs.total) cuota1_sim
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro
  join av30_proceso.eac e 
        on e.eac = s.eac
  join av30_proceso.eac eb 
        on eb.eac = e.eac_base
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
       -- and p.cod_comuna = '01101'
  join av30_simulacion.predio ps 
        on ps.id_proceso = s.id_avaluo 
       and ps.rol = p.rol
       and ps.es_futuro = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento ae
        on ae.id_proceso = s.id_avaluo 
       and ae.rol = p.rol
  left join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
	   and c.rol = p.rol
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
	   and cs.rol = p.rol
       and cs.cuota = c.num_cuota
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
 where s.eac = '19'
   and s.simulacion >= 0
 group by 1, 2, 3, 4, 5, 6, 7
 order by s.simulacion;

-- parametros utilizados
select s.id,
       s.fecha_proceso,
       s.simulacion,
       s.descripcion,
       pp.nombre param_proceso,
       s.id_param_proceso,
       s.id_param_factor_altura,
       s.id_param_factor_construccion,
       s.id_param_factor_frente_fondo,
       s.id_param_valor_construccion,
       pp.ano_depreciacion 
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp on pp.id = s.id_param_proceso
 where s.eac = '19'
   and (s.simulacion >= 0)
 order by 2;

-- factores utilizados
select s.simulacion,
       count(*),
       sum(case when l.tipo_terreno      = 1 then 1 else 0 end) count_t,
       sum(case when l.tipo_construccion = 1 then 1 else 0 end) count_c,
       -- factores terreno
       sum(case when lt.factor_ah           <> 1 then lt.factor_ah else 0 end)           fah,
       sum(case when lt.factor_altura       <> 1 then lt.factor_altura else 0 end)       fal,
       sum(case when lt.factor_frente_fondo <> 1 then lt.factor_frente_fondo else 0 end) fff,
       sum(lt.valor_unitario) vut,
       -- factores construccion
       sum(case when lc.factor_comuna       <> 1 then lc.factor_comuna else 0 end)       fconstr,
       sum(case when lc.factor_condicion    <> 1 then lc.factor_condicion else 0 end)    fcond,
       sum(case when lc.factor_depreciacion <> 1 then lc.factor_depreciacion else 0 end) fdepr,
       sum(lc.valor_unitario) vuc
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_general.comuna_proceso cp 
        on cp.cod_comuna = p.cod_comuna
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
  left join av30_simulacion.linea_construccion lc 
        on lc.id_proceso = s.id_avaluo
       and lc.rol = p.rol 
       and l.tipo_construccion = 1
       and lc.num_linea = l.num_linea
  left join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = p.rol 
       and l.tipo_terreno = 1
       and lt.num_linea = l.num_linea
 where s.eac = '19'
   and s.simulacion in (0, 3, 6, 13)
 group by 1
 order by s.simulacion;

-- diferencias en avaluo terreno
select a.avaluo - l.avaluo,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.simulacion = 0
 group by 1
 order by 2 desc, 1
 limit 1000;

-- diferencias en avaluo construccion
select a.avaluo - l.avaluo,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.simulacion = 0
 group by 1
 order by 2 desc, 1
 limit 1000;

-- diferencias en avaluo
select a.avaluo - p.avaluo,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
 where s.simulacion = 0
 group by 1
 order by 2 desc, 1 
 limit 1000;

 -- diferencias en avaluo
select s.simulacion,
       count(*)
/*
select p.rol,
       p.tipo,
       p.cod_destino,
       p.avaluo,
       a.avaluo,
       p.avaluo_exento_dw,
       round(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1)) avaluo_exento_ajustado,
       e.avaluo_exento,
       p.moneda_avaluo_exento_dw
       */
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
	   and a.rol = p.rol
  /* left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
	   and ipc.moneda2 = p.moneda_avaluo_exento_dw
  */
 -- where p.tipo in ('RI', 'RP')
 where abs(p.avaluo - a.avaluo) > 100000
 group by 1
 order by 1;

select c.nombre,
       p.rol,
       case p.tipo when 'RP' then 'padre'
                   when 'PA' then 'hijo'
                   when 'BC' then 'bien común'
                   else case when p.tiene_bien_comun = 1 
                             then 'copropiedad'
                             else 'individual'
						end
       end,
       p.eac_base,
       p.cod_destino,
       p.rol_padre,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo,
       a.avaluo_terreno,
       a.avaluo_construccion,
       a.avaluo_bienes_comunes,
       a.avaluo_global,
       a.avaluo
       -- l.tipo,
       -- l.num_linea,
       -- l.avaluo,
       -- la.avaluo,
       -- l.factor_frente_fondo,
       -- lt.factor_frente_fondo,
       -- l.factor_corrector_terreno,
       -- lt.factor_corrector_terreno,
       -- l.factor_superficie,
       -- lt.factor_superficie
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  /*
       and p.rol = '151080275000006' 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
	   and l.rol = p.rol */
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
	   and a.rol = p.rol
  /*
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
	   and lt.rol = p.rol
  join av30_simulacion.linea_avaluo la
        on la.id_proceso = s.id_avaluo
	   and la.rol = p.rol */
 where s.simulacion = 0
   and abs(p.avaluo - a.avaluo) > 100000
 order by abs(p.avaluo - a.avaluo) desc, p.rol
 limit 1000;

-- diferencias en avaluo exento
select s.simulacion,
       count(*)
/*
select p.rol,
       p.tipo,
       p.cod_destino,
       p.avaluo,
       a.avaluo,
       p.avaluo_exento_dw,
       round(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1)) avaluo_exento_ajustado,
       e.avaluo_exento,
       p.moneda_avaluo_exento_dw
       */
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
	   and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
 -- where p.tipo in ('RI', 'RP')
 where abs(p.avaluo - a.avaluo) <= 100000
   and abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) > 100000
 group by 1
 order by 1;

select c.nombre,
       p.rol,
       case p.tipo when 'RP' then 'padre'
                   when 'PA' then 'hijo'
                   when 'BC' then 'bien común'
                   else case when p.tiene_bien_comun = 1 
                             then 'copropiedad'
                             else 'individual'
						end
       end,
       p.eac_base,
       p.cod_destino,
       p.avaluo as avaluo_vigente,
       p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) as avaluo_exento_vigente,
       a.avaluo,
       e.avaluo_exento,
       case e.tipo_avaluo_exento when 'PARTE' then 'padre-hijos'
                                 when 'DESTN' then 'exención habitacional'
                                 when 'FACTR' then 'exención particular (cod exención)'
                                 when 'PLEDE' then 'exención plenos derechos'
                                 else e.tipo_avaluo_exento
       end
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
	   and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
 where s.simulacion = 0
   and abs(p.avaluo - a.avaluo) <= 100000
   and abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) 
           - coalesce(e.avaluo_exento, 0)
          ) > 2000
   and abs(p.avaluo
           - p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) 
           - a.avaluo
           + coalesce(e.avaluo_exento, 0)
          ) > 2000
 order by abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) desc, p.rol
 limit 1000;

-- exenciones DFL/2 con superficie > 500
select p.rol,
       p.tipo,
       p.superficie,
       p.superficie_agregada,
       a.avaluo_terreno,
       a.avaluo_construccion,
       a.avaluo,
       (a.avaluo_terreno * 500 / p.superficie_agregada + a.avaluo_construccion)
                                * 50 
                                / a.avaluo 
                                / 100 -- valor es %
	   as factor,
       (a.avaluo_terreno * 500 / p.superficie_agregada + a.avaluo_construccion)
                                * 50 
                                / a.avaluo 
                                / 100 -- valor es %
       * a.avaluo
       as avaluo_exento
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol in ('151080242100047', '151080069200106', '151080243500583')
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
 where s.simulacion = 0;

-- cuotas
select s.simulacion,
       cc.id,
       c.neta,
       c.sobretasa,
       c.adicional,
       c.total,
       round(c.total / coalesce(ipc.factor_actualizacion, 1)) cuota_vigente_ajustada,
       cs.total cuota_simulacion
  from av30_proceso.proceso s
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.num_cuota = 1 
  join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
	   and cs.rol = c.rol
       and cs.cuota = c.num_cuota
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = cc.moneda
 where s.simulacion = 0
 limit 20;

-- diferencias en cuotas
select s.simulacion,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
	   and a.rol = p.rol
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1 
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
       and cs.rol = p.rol
       and cs.cuota = c.num_cuota
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = cc.moneda
 where abs(p.avaluo - a.avaluo) <= 100000
   and abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) <= 100000
   and abs(round(c.total / coalesce(ipc.factor_actualizacion, 1)) - cs.total) > 1000
 group by 1
 order by 1;

select c.nombre,
       p.rol,
       case p.tipo when 'RP' then 'padre'
                   when 'PA' then 'hijo'
                   when 'BC' then 'bien común'
                   else case when p.tiene_bien_comun = 1 
                             then 'copropiedad'
                             else 'individual'
                   end
       end,
       p.eac_base,
       p.cod_destino,
       p.avaluo as avaluo_vigente,
       p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) as avaluo_exento_vigente,
       round(c.neta / coalesce(ipc.factor_actualizacion, 1)) neta1_vigente,
       round(c.adicional / coalesce(ipc.factor_actualizacion, 1)) adicional1_vigente,
       round(c.sobretasa / coalesce(ipc.factor_actualizacion, 1)) sobretasa1_vigente,
       round(c.total / coalesce(ipc.factor_actualizacion, 1)) cuota1_vigente,
       a.avaluo,
       e.avaluo_exento,
       sag.cuota_semestral,
       cs.neta,
       cs.adicional,
       cs.sobretasa,
       cs.total cuota1_simulacion
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1 
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id_avaluo 
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
       and cs.rol = p.rol
       and cs.cuota = c.num_cuota
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = cc.moneda
 where s.simulacion = 0
   and abs(p.avaluo - a.avaluo) <= 100000
   and abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) <= 100000
   and abs(round(c.total / coalesce(ipc.factor_actualizacion, 1)) - cs.total) > 10000
 order by abs(round(c.total / coalesce(ipc.factor_actualizacion, 1)) - cs.total) desc
 limit 1000;

-- cantidad de lineas de terreno (total, con diferencias)
select count(*)
  from av30_proceso.proceso s 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.simulacion = 0
   -- and coalesce(l.avaluo, 0) <> coalesce(a.avaluo, 0)
   -- and abs(coalesce(l.avaluo, 0) - coalesce(a.avaluo, 0)) > 20
   ;

-- cantidad de lineas de construccion (total, con diferencias)
select count(*)
  from av30_proceso.proceso s 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.tipo_construccion = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.simulacion = 0
   -- and coalesce(l.avaluo, 0) <> coalesce(a.avaluo, 0)
   -- and abs(coalesce(l.avaluo, 0) - coalesce(a.avaluo, 0)) > 20
   ;

-- cantidad de predios (total, con diferencias)
select count(*)
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
 where s.simulacion = 0
   -- and coalesce(p.avaluo, 0) <> coalesce(a.avaluo, 0)
   -- and abs(coalesce(p.avaluo, 0) - coalesce(a.avaluo, 0)) > 20
   ;

-- diferencias factor frente fondo (SQL para ver diferencias en cualquier factor)
select count(*)
       /* p.rol,
       p.eac_base,
       l.factor_frente_fondo,
       t.factor_frente_fondo,
       l.factor_corrector_terreno,
       t.factor_corrector_terreno */
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
	   and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id_avaluo
	   and t.rol = l.rol
       and t.num_linea = l.num_linea
       and coalesce(t.factor_frente_fondo, 1) <> l.factor_frente_fondo
 where s.simulacion = 0
   -- and coalesce(l.avaluo, 0) <> coalesce(a.avaluo, 0)
   -- and abs(coalesce(l.avaluo, 0) - coalesce(a.avaluo, 0)) > 20
   ;

-- diferencias factor frente fondo (SQL para ver diferencias en cualquier factor)
select count(*)
       /* p.rol,
       p.eac_base,
       l.factor_frente_fondo,
       t.factor_frente_fondo,
       l.factor_corrector_terreno,
       t.factor_corrector_terreno */
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_simulacion.linea_construccion c
        on c.id_proceso = s.id_avaluo
       and c.rol = l.rol
       and c.num_linea = l.num_linea
       and coalesce(c.factor_depreciacion, 1) <> l.factor_depreciacion
 where s.simulacion = 0
   -- and coalesce(l.avaluo, 0) <> coalesce(a.avaluo, 0)
   -- and abs(coalesce(l.avaluo, 0) - coalesce(a.avaluo, 0)) > 20
   ;

insert into dif_avaluo_terreno(
       rol,
       linea,
       avaluo_vigente,
       avaluo_simulacion)
select p.rol,
       l.num_linea,
       l.avaluo,
       a.avaluo
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.simulacion = 0
   and abs(coalesce(l.avaluo, 0) - coalesce(a.avaluo, 0)) > 20;

update dif_avaluo_terreno d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id_avaluo
	   and t.rol = l.rol
       and t.num_linea = l.num_linea
       and coalesce(t.factor_frente_fondo, 1) <> coalesce(l.factor_frente_fondo, 1)
   set d.analisis = 'diferencia en coef frente fondo';

update dif_avaluo_terreno d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id_avaluo
       and t.rol = l.rol
       and t.num_linea = l.num_linea
       and coalesce(t.factor_superficie, 1) <> coalesce(l.factor_superficie, 1)
   set d.analisis = 'diferencia en coef superficie'
 where d.analisis is null;

insert into dif_avaluo_construccion(
       rol,
       linea,
       avaluo_vigente,
       avaluo_simulacion)
select p.rol,
       l.num_linea,
       l.avaluo,
       a.avaluo
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.simulacion = 0
   and abs(coalesce(l.avaluo, 0) - coalesce(a.avaluo, 0)) > 20;

update dif_avaluo_construccion d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_construccion t
        on t.id_proceso = s.id_avaluo
       and t.rol = l.rol
       and t.num_linea = l.num_linea
       and coalesce(t.factor_depreciacion, 1) <> coalesce(l.factor_depreciacion, 1)
   set d.analisis = 'diferencia en coef depreciacion'
 where d.analisis is null;

insert into dif_avaluo_predio(
    rol,
    avaluo_vigente,
    avaluo_simulacion)
select p.rol,
       p.avaluo,
       a.avaluo
  from av30_proceso.proceso s 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
	   and a.rol = p.rol
 where s.simulacion = 0
   and abs(coalesce(p.avaluo, 0) - coalesce(a.avaluo, 0)) > 20;

update dif_avaluo_predio d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol 
  join dif_avaluo_terreno t
        on t.rol = d.rol
  join dif_avaluo_construccion c
        on c.rol = d.rol
   set d.analisis = 'diferencia en terreno y construccion'
 where d.analisis is null;

update dif_avaluo_predio d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol 
  join dif_avaluo_terreno t
        on t.rol = d.rol
  join dif_avaluo_construccion c
        on c.rol = d.rol
   set d.analisis = 'diferencia en terreno y construccion'
 where d.analisis is null;

update dif_avaluo_predio d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol 
  join dif_avaluo_terreno t
        on t.rol = d.rol
   set d.analisis = 'diferencia en terreno'
 where d.analisis is null;

update dif_avaluo_predio d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol 
  join dif_avaluo_construccion t
        on t.rol = d.rol
   set d.analisis = 'diferencia en construccion'
 where d.analisis is null;

update dif_avaluo_predio d
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = d.rol
   set d.tipo = p.tipo,
       d.tiene_bien_comun = p.tiene_bien_comun,
       d.rol_padre = p.rol_padre;

update dif_avaluo_predio d
  join av30_proceso.proceso s 
        on s.simulacion = 0
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo
       and a.rol = d.rol 
   set d.analisis = 'participacion en bien comun dividida por 100'
 where d.analisis is null
   and d.tiene_bien_comun = 1
   and d.avaluo_vigente > d.avaluo_simulacion
   and (d.avaluo_vigente - d.avaluo_simulacion) / a.avaluo_bienes_comunes between 98 and 100;

update dif_avaluo_predio d
  join dif_avaluo_predio h
        on h.rol_padre = d.rol
   set d.analisis = 'padre con hijo con diferencia'
 where d.analisis is null
   and d.tipo = 'RP';

update dif_avaluo_predio d
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = d.rol
   set d.analisis = 'avaluo catastro no contempla bien comun'
 where d.analisis is null
   and d.tiene_bien_comun = 1
   and d.avaluo_simulacion > d.avaluo_vigente
   and (d.avaluo_simulacion - d.avaluo_vigente) / a.avaluo_bienes_comunes between 0.99 and 1.01;

update dif_avaluo_predio d
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = d.rol
  left join av30_catastro.bien_comun bc 
        on bc.id_catastro = s.id_catastro
       and bc.rol_predio = d.rol
   set d.analisis = 'participacion en bien comun no esta disponible'
 where d.analisis is null
   and p.tiene_bien_comun = 1
   and p.avaluo > a.avaluo
   and abs(p.avaluo_construccion - a.avaluo_lineas_construccion) < 1000
   and abs(p.avaluo_terreno - a.avaluo_lineas_terreno) < 1000
   and coalesce(a.avaluo_bienes_comunes, 0) = 0
   and bc.id_catastro is null;

-- para ver situacion:
select tipo,
       tiene_bien_comun,
       analisis,
       count(*)
  from dif_avaluo_predio
 group by 1, 2, 3
 order by 1, 2, 3;
