-- resumen general
select s.simulacion,
       e.eac_negocio,
       s.descripcion,
       case when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_simulacion,
       case when pp.ano_depreciacion is not null then pp.ano_depreciacion when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_depreciacion,
       pp.factor_terreno,
       pp.factor_construccion,
       count(*),
       0 as exencion_habitacional,
       sum(p.avaluo_terreno),
       sum(p.avaluo_construccion),
       sum(p.avaluo),
       sum(round(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_ajustado,
       sum(round(c.total / coalesce(ipcc.factor_actualizacion, 1))) cuota1_vigente,
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion),
       sum(a.avaluo_bienes_comunes_terreno),
       sum(a.avaluo_bienes_comunes_construccion),
       sum(a.avaluo_bienes_comunes),
       0 as total_terreno,
       0 as total_construccion,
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
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id_avaluo 
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id_avaluo 
       and cs.rol = p.rol
       and cs.cuota = c.num_cuota
  left join av30_catastro_ext.filtro_predio fp 
        on fp.id_catastro = s.id_catastro 
       and fp.rol = p.rol 
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
 where s.eac = '19'
   and s.simulacion = 0
   and fp.rol is null
 group by 1, 2, 3, 4, 5, 6, 7
 order by s.simulacion;

-- count total y diferencias en predios
select count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
 where s.simulacion = 0
   and p.avaluo <> a.avaluo;
   
-- count total y diferencias en lineas
select l.tipo,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = l.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea
 where s.simulacion = 0
   and l.avaluo <> a.avaluo
 group by 1
 order by 1;

-- lineas de terreno con diferencias > $20 no explicadas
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
       l.num_linea,
       l.cod_ah,
       v14.valor,
       v15.valor,
       l.superficie,
       t.valor_unitario,
       t.factor_guia_terreno,
       t.factor_corrector_terreno,
       l.avaluo,
       a.avaluo
  from av30_proceso.proceso s
  join av30_verificacion.sim0_dif_avaluo_terreno d
        on d.id_proceso = s.id 
       and d.analisis is null
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = d.rol
       and l.tipo_terreno = 1
       and l.num_linea = d.linea
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = d.rol 
       and a.tipo = l.tipo
       and a.num_linea = d.linea
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id_avaluo 
       and t.rol = d.rol 
       and t.num_linea = d.linea
  left join av30_proceso.valor_terreno_eac v14
        on v14.eac = '14'
       and v14.cod_comuna = l.cod_comuna_cnp
       and v14.cod_ah = l.cod_ah 
  left join av30_proceso.valor_terreno_eac v15
        on v15.eac = '15'
       and v15.cod_comuna = l.cod_comuna_cnp
       and v15.cod_ah = l.cod_ah 
 where s.simulacion = 0
 order by abs(l.avaluo - a.avaluo) desc, p.rol
 limit 1000;

-- lineas de construccion con diferencias > $20 no explicadas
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
       l.num_linea,
       l.superficie,
       l.cod_clase,
       l.calidad,
       t.valor_unitario,
       coalesce(t.factor_comuna, 1),
       coalesce(t.factor_condicion, 1),
       coalesce(t.factor_corrector_comercial, 1),
       coalesce(t.factor_depreciacion, 1),
       coalesce(t.factor_guia_comercial, 1),
       coalesce(t.factor_otros, 1),
       coalesce(t.factor_pisos, 1),
       l.avaluo,
       a.avaluo
  from av30_proceso.proceso s
  join av30_verificacion.sim0_dif_avaluo_construccion d
        on d.id_proceso = s.id 
       and d.analisis is null
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = d.rol
       and l.tipo_construccion = 1
       and l.num_linea = d.linea
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = d.rol 
       and a.tipo = l.tipo
       and a.num_linea = d.linea
  join av30_simulacion.linea_construccion t
        on t.id_proceso = s.id_avaluo 
       and t.rol = d.rol 
       and t.num_linea = d.linea
 where s.simulacion = 0
 order by abs(l.avaluo - a.avaluo) desc, p.rol
 limit 1000;

-- predios con diferencias en avaluo > $20 no explicadas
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
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_verificacion.sim0_dif_avaluo d
        on d.id_proceso = s.id 
       and d.rol = p.rol
       and d.analisis is null
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_verificacion.sim0_dif_avaluo_terreno dt
        on dt.id_proceso = s.id 
       and dt.rol = p.rol
  left join av30_verificacion.sim0_dif_avaluo_construccion dc
        on dc.id_proceso = s.id 
       and dc.rol = p.rol
 where s.simulacion = 0
   and dt.rol is null
   and dc.rol is null
 order by abs(p.avaluo - a.avaluo) desc, p.rol
 limit 1000;

-- predios con diferencias en avaluo exento > $20 no explicadas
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
       p.superficie,
       p.superficie_agregada,
       p.superficie_construccion,
       p.avaluo as avaluo_vigente,
       p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) as avaluo_exento_vigente,
       a.avaluo_lineas_terreno,
       a.avaluo_lineas_construccion,
       a.avaluo,
       e.avaluo_exento,
       case e.tipo_avaluo_exento when 'PARTE' then 'padre-hijos'
                                 when 'DESTN' then 'habitacional'
                                 when 'FACTR' then 'particular'
                                 when 'PLEDE' then 'plenos derechos'
                                 else e.tipo_avaluo_exento
       end,
       f.cod_exencion,
       f.ano_exencion,
       ex.factor,
       d2.fraccion_dfl2,
       d500.factor
  from av30_proceso.proceso s
  join av30_verificacion.sim0_dif_avaluo_exento d
        on d.id_proceso = s.id 
       and d.analisis is null
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = d.rol
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor f
        on f.id_proceso = s.id_avaluo
       and f.rol = p.rol
  left join av30_general.exencion ex 
        on ex.codigo = f.cod_exencion
  left join av30_param_predio.dfl2 d2 
        on d2.id_param = s.id_param_dfl2 
       and d2.rol = p.rol 
  left join av30_simulacion.predio_exencion_factor_dfl2_500 d500 
        on d500.id_proceso = s.id_avaluo 
       and d500.rol = p.rol 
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

-- diferencias en contribuciones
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
       p.avaluo_exento_dw / coalesce(ipc_dw.factor_actualizacion, 1) as avaluo_exento_vigente,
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
  left join av30_verificacion.sim0_dif_avaluo_terreno dt
        on dt.id_proceso = s.id 
       and dt.rol = p.rol 
  left join av30_verificacion.sim0_dif_avaluo_construccion dc
        on dc.id_proceso = s.id 
       and dc.rol = p.rol 
  left join av30_verificacion.sim0_dif_avaluo dp
        on dp.id_proceso = s.id 
       and dp.rol = p.rol 
  left join av30_verificacion.sim0_dif_avaluo_exento de
        on de.id_proceso = s.id 
       and de.rol = p.rol 
  left join av30_catastro_ext.filtro_predio fp 
        on fp.id_catastro = s.id_catastro 
       and fp.rol = p.rol 
  left join av30_general.cambio_moneda ipc_dw 
        on ipc_dw.moneda1 = 20221 
       and ipc_dw.moneda2 = p.moneda_avaluo_exento_dw
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = cc.moneda
 where s.simulacion = 0
   -- and abs(p.avaluo - a.avaluo) <= 100000
   -- and abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) <= 100000
   and fp.rol is null
   and dp.rol is null
   and dt.rol is null
   and dc.rol is null
   and de.rol is null
   and abs(round(c.total / coalesce(ipc.factor_actualizacion, 1)) - cs.total) > 10000
 order by abs(round(c.total / coalesce(ipc.factor_actualizacion, 1)) - cs.total) desc
 limit 1000;

-- otros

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

-- avaluo predios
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

-- para ver situacion:
select tipo,
       tiene_bien_comun,
       analisis,
       count(*)
  from dif_avaluo_predio
 group by 1, 2, 3
 order by 1, 2, 3;
