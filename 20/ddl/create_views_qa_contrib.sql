use qa;

/* drop views */

drop view if exists qa.v_contrib cascade;
drop view if exists qa.v_dif_contrib cascade;
drop view if exists qa.v_distrib_cuota1 cascade;

create view v_contrib as
select inf.situacion,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.tiene_bien_comun,
       p.eac_base,
       p.cod_destino,
       p.cod_ubicacion,
       case when inc.id_proceso is null then 0 else 1 end as incluido,
       case when exc.id_proceso is null then 0 else 1 end as excluido,
       p.inicio_sobretasa,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_abandono,
       p.avaluo_total,
       round(p.avaluo_total 
           * coalesce(cam.factor_actualizacion, 1))
	     as avaluo_total_ajustado,
       p.avaluo_exento,
       round(p.avaluo_exento 
           * coalesce(cam.factor_actualizacion, 1))
	     as avaluo_exento_ajustado,
	   p.tipo_avaluo_exento,
       t.tasa,
       s.cuota_base_minima,
       coalesce(cam.factor_actualizacion, 1) as factor_actualizacion,

       c0.cuota_sin_benef_alza_gradual cuota_sin_alza_gradual_anterior,
       c1.cuota_comparacion,
       c1.cuota_base,
       c1.cuota_sin_benef_alza_gradual,
       c1.cuota_adicional,
       c1.hay_sobretasa,
       c1.cuota_sobretasa,
       c1.cuota_neta1 neta1,
       c1.cuota_neta2 neta2,
       c1.cuota1,
       c1.cuota2

  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.contribucion c1
        on c1.id_proceso = s.id         
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.rol = c1.rol
  join qa.predio_informe inf
        on inf.rol = p.rol

  -- ojo, falta incluir tasa 0 para comunas excluidas,
  -- no basta con un or sobre t.cod_comuna, 
  -- porque recuperaria 2 filas...
  -- ademas, esto esta en duro en el query que destino = null,
  -- esto es diferente para reavaluos habitacionales
  join avaluo20.proceso_tasa t
        on t.id_proceso = s.id
       and t.es_final = 1
       and t.cod_comuna is null
       and t.cod_destino is null
  join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.brtmpnosne inc
        on inc.id_proceso = s.id
       and inc.rol = p.rol_actual
  left join avaluo20.brsimsobretasa exc
        on exc.id_proceso = s.id
       and exc.rol = p.rol 
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = c1.rol          
       
 order by 1, 2, 3, 4
 -- limit 200
;

create view v_dif_contrib as
select '' as situacion,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.tiene_bien_comun,
       p.eac_base,
       p.cod_destino,
       p.cod_ubicacion,
       case when inc.id_proceso is null then 0 else 1 end as incluido,
       case when exc.id_proceso is null then 0 else 1 end as excluido,
       p.inicio_sobretasa,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_abandono,
       p.avaluo_total_anterior,
       round(p.avaluo_total_anterior 
           * coalesce(caa.factor_actualizacion, 1) 
		   * coalesce(cam.factor_actualizacion, 1))
	     as avaluo_total_anterior_ajustado,
       p.avaluo_exento_anterior,
       round(p.avaluo_exento_anterior 
           * coalesce(caa.factor_actualizacion, 1)
		   * coalesce(cam.factor_actualizacion, 1))
	     as avaluo_exento_anterior_ajustado,
       round(p.avaluo_exento_anterior_ext 
           * coalesce(caa.factor_actualizacion, 1)
		   * coalesce(cam.factor_actualizacion, 1))
	     as avaluo_exento_anterior_ext,
	   p.tipo_avaluo_exento_anterior,
       p.avaluo_total,
       round(p.avaluo_total 
           * coalesce(cam.factor_actualizacion, 1))
	     as avaluo_total_ajustado,
       p.avaluo_exento,
       round(p.avaluo_exento 
           * coalesce(cam.factor_actualizacion, 1))
	     as avaluo_exento_ajustado,
	   p.tipo_avaluo_exento,
       t0.tasa tasa_anterior,
       coalesce(caa.factor_actualizacion, 1) * coalesce(cam.factor_actualizacion, 1)
         as factor_actualizacion_anterior,
       t.tasa,
       round(round(s.cuota_base_minima) * coalesce(cam.factor_actualizacion, 1)),
       coalesce(cam.factor_actualizacion, 1) as factor_actualizacion,

       p.cuota_comparacion,
       p.cuota_base,
       p.cuota_sin_benef_alza_gradual,
       c1.cuota_adicional,
       c1.hay_sobretasa,
       c1.cuota_sobretasa,
       c1.cuota_neta1 neta1,
       c1.cuota_neta2 neta2,
       c1.cuota1,
       c1.cuota2,

       c0.cuota_comparacion cuota_comparacion_inf,
       c0.cuota_base cuota_base_inf,
       c0.cuota_sin_benef_alza_gradual sin_alza_gradual_inf,
       c0.cuota_adicional adicional_inf,
       c0.hay_sobretasa hay_sobretasa_inf,
       c0.cuota_sobretasa sobretasa_inf,
       c0.cuota_neta1 neta1_inf,
       c0.cuota_neta2 neta2_inf,
       c0.cuota1 cuota1_inf,
       c0.cuota2 cuota2_inf,
       
       c1.cuota1 - c0.cuota1 dif_cuota1

  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.contribucion c0 
        on c0.id_proceso = s.id_catastro
  join avaluo20.contribucion c1
        on c1.id_proceso = s.id 
       and c1.rol = c0.rol 
       and c1.avaluo_total = c0.avaluo_total
       and c1.avaluo_exento = c0.avaluo_exento
       -- and c1.cuota1 != c0.cuota1 
       
       -- por ahora
       -- and -1000 <= c1.cuota1 - c0.cuota1 
       -- and c1.cuota1 - c0.cuota1 < 0

  -- por ahora
  join qa.dif_contrib d
        on d.rol = c0.rol
        
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.rol = c1.rol

  -- ojo, falta incluir tasa 0 para comunas excluidas,
  -- no basta con un or sobre t.cod_comuna, 
  -- porque recuperaria 2 filas...
  -- ademas, esto esta en duro en el query que destino = null,
  -- esto es diferente para reavaluos habitacionales
  join avaluo20.proceso_tasa t
        on t.id_proceso = s.id
       and t.es_final = 1
       and t.cod_comuna is null
       and t.cod_destino is null
  join avaluo20.eac_tasa t0
        on t0.eac = p.eac_base
       and t0.cod_comuna is null
       and t0.cod_destino is null

  join avaluo20.eac eab
        on eab.eac = p.eac_base
  join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.brtmpnosne inc
        on inc.id_proceso = s.id
       and inc.rol = p.rol_actual
  left join avaluo20.brsimsobretasa exc
        on exc.id_proceso = s.id
       and exc.rol = p.rol 
  left join avaluo20.cambio_moneda caa
        on caa.moneda1 = eab.moneda
       and caa.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
       
 order by c1.cuota1 - c0.cuota1 desc,
       c0.rol
 -- limit 200
;

create view v_distrib_cuota1 as
select r.desde,
       r.hasta,
       count(*) 
  from avaluo20.v_ultima_simulacion s
  join avaluo20.contribucion c0 
        on c0.id_proceso = s.id_catastro
  join avaluo20.contribucion c1
        on c1.id_proceso = s.id
       and c1.rol = c0.rol 
  join qa.rango r
        on (r.desde is null or r.desde <= c1.cuota1 - c0.cuota1)
       and (r.hasta is null or c1.cuota1 - c0.cuota1 < r.hasta)
 group by r.desde,
       r.hasta
 order by r.desde;
