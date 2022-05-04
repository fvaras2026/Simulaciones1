use avaluo;

/* drop views */

drop view if exists v_cambios_comuna cascade;
drop view if exists v_contribucion cascade;
drop view if exists v_linea cascade;
drop view if exists v_predio cascade;
drop view if exists v_simulacion cascade;

/* create views */

create view v_contribucion as
select id_simulacion,
       rol,
       ano_eac,
       cuota,
       ano,
       semestre,
       contribucion_sin_benef_alza_gradual,
       contribucion_neta,
       contribucion_adicional,
       contribucion_sobretasa,
       contribucion_neta_bam,
       contribucion_adicional_bam,
       contribucion_sobretasa_bam,
       contribucion_total
  from sim_contribucion;

create view v_linea as
select l.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       l.eac,
       l.rol_actual as rol,
       l.rol as rol_cnp,
       l.tipo,
       l.num_linea,
       l.ano_construccion,
       c.cod_comuna,
       c.nombre_comuna comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       l.cod_ah,
       ah.nombre_ah area_homogenea,
       d.cod_destino,
       d.descripcion destino,
       dl.cod_destino cod_destino_linea,
       dl.descripcion destino_linea,
       -- l.cod_clase_catastro,
       -- l.calidad_catastro,
       -- l.cod_clase_mapeo,
       -- l.calidad_mapeo,
       -- l.calidad_particular,
       l.cod_clase,
       cl.descripcion clase,
       l.calidad,
       l.superficie,
       l.numero_piso,
       l.frente,
       l.fondo,
       -- l.fondo_externo,
       l.cuoc_frente_fondo,
    
       -- factores lineas terreno
       l.factor_frente_fondo,
       -- l.factor_superficie_general,
       -- l.factor_superficie_particular,
       l.factor_superficie,
       l.factor_frente_fondo_sup,
       -- l.cod_excepcion_catastro,
       -- l.factor_excepcion_catastro,
       -- l.cod_excepcion_catastro_rev,
       -- l.factor_excepcion_catastro_rev,
       -- l.cod_excepcion_particular,
       -- l.factor_excepcion_particular,
       l.cod_excepcion,
       l.factor_excepcion,
       l.factor_altura,
       l.factor_comuna_ah,
       l.factor_guia_terreno,
       l.factor_terreno,

       -- factores lineas construccion
       l.factor_depreciacion,
       l.factor_guia_comercial,
       l.factor_corrector_comercial,
       l.factor_comunal,
       l.factor_otros,
       l.cod_condicion,
       clc.descripcion condicion_especial,
       l.factor_condicion,
       -- valor_unitario_uf,
       l.valor_unitario,
       l.avaluo_calculado,
       l.avaluo_externo,
       l.avaluo
  from sim_linea l
  join simulacion s 
        on s.id = l.id_simulacion
  left join comuna c 
        on c.cod_comuna = l.cod_comuna
  left join direccion_regional dr 
        on dr.cod_direccion_regional = c.cod_direccion_regional
  left join area_homogenea ah
        on ah.id_simulacion = l.id_simulacion 
       and ah.cod_comuna = l.cod_comuna
       and ah.cod_ah = l.cod_ah
  left join destino d 
        on d.cod_destino = l.cod_destino_predio
  left join destino dl
        on dl.cod_destino = l.cod_destino
  left join clase cl 
        on cl.id_simulacion = l.id_simulacion 
       and cl.cod_clase = l.cod_clase
  left join condicion_linea_construccion clc
        on clc.cod_condicion = l.cod_condicion;

create view v_predio as
select p.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       'simulado' as tiempo,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       p.cod_ah,
       p.factor_altura,
       p.cod_excepcion,
       concat(p.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       p.factor_excepcion,
       p.manzana,
       p.num_predio,
       p.cod_destino,
       d.descripcion destino,
       p.superficie,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       -- p.cod_exencion1,
       -- e1.descripcion exencion1,
       -- p.ano_exencion1,
       -- p.factor_exencion1,
       -- p.cod_exencion2,
       -- e2.descripcion exencion2,
       -- p.ano_exencion2,
       -- p.factor_exencion2,
       -- p.cod_exencion_particular,
       -- p.factor_exencion_particular,
       p.factor_exencion,
       p.cod_exencion,
       p.tasa_menor_anterior,
       p.tasa_mayor_anterior,
       p.tasa_menor,
       p.tasa_mayor,
       pe.avaluo_terreno as avaluo_terreno_anterior,
       pe.avaluo_construccion as avaluo_construccion_anterior,
       pe.avaluo_total_anterior,
       pe.avaluo_exento_anterior,
       -- p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado as avaluo_afecto_anterior,
       pe.avaluo_total_anterior - pe.avaluo_exento_anterior as avaluo_afecto_anterior,
       case when pe.avaluo_total_anterior > pe.avaluo_exento_anterior then 1 else 0 end as afecto_anterior,
       -- p.avaluo_exento_comuna_anterior,
       0 as avaluo_exento_comuna_anterior,
       -- p.avaluo_exento_factor_anterior,
       0 as avaluo_exento_factor_anterior,
       -- p.avaluo_exento_partes_anterior,
       0 as avaluo_exento_partes_anterior,
       -- p.avaluo_exento_habita_anterior,
       0 as avaluo_exento_habita_anterior,
       -- p.avaluo_exento_anterior_ajustado,
       0 as avaluo_exento_anterior_ajustado,
       p.avaluo_lineas_terreno as avaluo_terreno,
       p.avaluo_lineas_construccion as avaluo_construccion,
       p.avaluo_global,
       p.factor_avaluo_global,
       p.avaluo_partes,
       p.avaluo_bienes_comunes,
       p.avaluo_total,
       p.avaluo_exento_comuna,
       p.avaluo_exento_factor,
       p.avaluo_exento_partes,
       p.avaluo_exento_habitacional,
       p.avaluo_exento,
       p.avaluo_afecto,
       p.afecto,
       p.hay_reavaluo,
       p.hay_sobretasa,
       p.cuota_comparacion,
       p.cuota_base,
       p.cuota_sin_benef_alza_gradual
  from sim_predio p
  join simulacion s on s.id = p.id_simulacion
  join predio_eac pe on pe.rol = p.rol 
  left join comuna c on c.cod_comuna = p.cod_comuna_actual
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = p.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = p.cod_excepcion
  -- left join exencion e1 on e1.cod_exencion = p.cod_exencion1
  -- left join exencion e2 on e2.cod_exencion = p.cod_exencion2
 where p.id_simulacion = 30
 
 union all

select sp.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       'actual' as tiempo,
       sp.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       sp.cod_ah,
       sp.factor_altura,
       sp.cod_excepcion,
       concat(sp.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       sp.factor_excepcion,
       sp.manzana,
       sp.num_predio,
       sp.cod_destino,
       d.descripcion destino,
       p.superficie,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       -- p.cod_exencion1,
       -- e1.descripcion exencion1,
       -- p.ano_exencion1,
       -- p.factor_exencion1,
       -- p.cod_exencion2,
       -- e2.descripcion exencion2,
       -- p.ano_exencion2,
       -- p.factor_exencion2,
       -- p.cod_exencion_particular,
       -- p.factor_exencion_particular,
       sp.factor_exencion,
       sp.cod_exencion,
       sp.tasa_menor_anterior,
       sp.tasa_mayor_anterior,
       sp.tasa_menor,
       sp.tasa_mayor,
       0 as avaluo_terreno_anterior,
       0 as avaluo_construccion_anterior,
       0 as avaluo_total_anterior,
       0 as avaluo_exento_anterior,
       0 as avaluo_afecto_anterior,
       0 as afecto_anterior,
       0 as avaluo_exento_comuna_anterior,
       0 as avaluo_exento_factor_anterior,
       0 as avaluo_exento_partes_anterior,
       0 as avaluo_exento_habita_anterior,
       0 as avaluo_exento_anterior_ajustado,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_global,
       sp.factor_avaluo_global,
       sp.avaluo_partes,
       sp.avaluo_bienes_comunes,
       p.avaluo_total_anterior as avaluo_total,
       sp.avaluo_exento_comuna,
       sp.avaluo_exento_factor,
       sp.avaluo_exento_partes,
       sp.avaluo_exento_habitacional,
       p.avaluo_exento_anterior as avaluo_exento,
       p.avaluo_total_anterior - p.avaluo_exento_anterior as avaluo_afecto,
       case when p.avaluo_total_anterior > p.avaluo_exento_anterior then 1 else 0 end as afecto,
       0 as hay_reavaluo,
       0 as hay_sobretasa,
       0 as cuota_comparacion,
       0 as cuota_base,
       0 as cuota_sin_benef_alza_gradual
  from sim_predio sp
  join simulacion s on s.id = sp.id_simulacion
  join predio_eac p on p.rol = sp.rol 
  left join comuna c on c.cod_comuna = sp.cod_comuna_actual
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
  -- left join exencion e1 on e1.cod_exencion = p.cod_exencion1
  -- left join exencion e2 on e2.cod_exencion = p.cod_exencion2
 where sp.id_simulacion = 30;
 
create view v_simulacion as
select id,
       eac,
       origen,
       simulacion,
       tipo,
       es_final,
       descripcion,
       fecha_creacion,
       fecha_proceso,
       max_incremento_cuota_1,
       max_incremento_cuota_anual,
       factor_contribucion_adicional,
       tasa_menor,
       tasa_mayor,
       cuota_base_minima,
       ipc_desde_creacion,
       factor_pc,
       factor_linea_terreno,
       factor_linea_construccion,
       piso_ref,
       uf,
       avaluo_exento_hab_anterior,
       avaluo_cambio_tasa_anterior,
       avaluo_total_anterior,
       avaluo_total,
       variacion_avaluo,
       avaluo_exento_hab_proyectado,
       avaluo_cambio_tasa_proyectado
  from simulacion;

create view sal_informe_impacto as
select id_simulacion_avaluo,
       id_simulacion_contrib,
       tiempo,
       cod_comuna,
       comuna,
       cod_direccion_regional,
       direccion_regional,
       sum(avaluo_total_anterior) avaluo_total_anterior,
       sum(avaluo_exento_anterior) avaluo_exento_anterior,
       sum(avaluo_terreno) avaluo_terreno,
       sum(avaluo_construccion) avaluo_construccion,
       sum(avaluo_total) avaluo_total,
       sum(avaluo_exento) avaluo_exento,
       sum(cuota_comparacion) cuota_comparacion,
       sum(cuota_base) cuota_base,
       sum(cuota_sin_benef_alza_gradual) cuota_sin_benef_alza_gradual,
       sum(cont_adicional) cont_adicional,
       sum(cont_sobretasa) cont_sobretasa,
       sum(cont_neta_1) cont_neta_1,
       sum(cont_neta_2) cont_neta_2,
       sum(cont_neta_8) cont_neta_8,
       sum(cuota1) cuota1,
       sum(cuota2) cuota2,
       sum(cuota8) cuota8
  from sal_contribucion
 group by id_simulacion_avaluo,
       id_simulacion_contrib,
       tiempo,
       cod_comuna,
       comuna,
       cod_direccion_regional,
       direccion_regional;

create view v_cambios_comuna as
select cc.cod_comuna_cnp,
       cc.cod_comuna_actual,
       c1.nombre_comuna,
       c1.cod_direccion_regional,
       c2.nombre_comuna,
       c2.cod_direccion_regional,
       count(*)
  from rol_cambio_comuna cc
  join comuna c1 on c1.cod_comuna = cc.cod_comuna_cnp
  join comuna c2 on c2.cod_comuna = cc.cod_comuna_actual
 group by cc.cod_comuna_cnp,
       cc.cod_comuna_actual,
       c1.nombre_comuna,
       c1.cod_direccion_regional,
       c2.nombre_comuna,
       c2.cod_direccion_regional;
