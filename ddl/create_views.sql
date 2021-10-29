use avaluo;

/* drop views */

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
       concat(s.origen, lpad(s.simulacion, 3, '0')),
       l.eac,
       coalesce(rcc.rol_actual, l.rol) as rol,
       l.rol as rol_cnp,
       l.tipo,
       l.num_linea,
       l.ano_construccion,
       c.cod_comuna,
       c.nombre_comuna comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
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
  left join rol_cambio_comuna rcc 
        on rcc.rol_cnp = l.rol
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  left join comuna c 
        on c.cod_comuna = coalesce(rcc.cod_comuna_actual, l.cod_comuna)
  left join direccion_regional dr 
        on dr.cod_direccion_regional = c.cod_direccion_regional
  left join area_homogenea ah
        on ah.id_simulacion = l.id_simulacion 
       and ah.cod_comuna = l.cod_comuna
       and ah.cod_ah = l.cod_ah
  left join destino d 
        on d.cod_destino = p.cod_destino
  left join destino dl
        on dl.cod_destino = l.cod_destino
  left join clase cl 
        on cl.id_simulacion = l.id_simulacion 
       and cl.cod_clase = l.cod_clase
  left join condicion_linea_construccion clc
        on clc.cod_condicion = l.cod_condicion
 -- where l.id_simulacion = 14
 ;

create view v_predio as
select p.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       coalesce(rcc.rol_actual, p.rol) as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       min(lt.cod_ah) cod_ah,
       max(lt.factor_altura) factor_altura,
       max(lt.cod_excepcion) cod_excepcion,
       max(lt.factor_excepcion) factor_excepcion,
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
       p.avaluo_total_anterior,
       p.avaluo_exento_anterior,
       p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado as avaluo_afecto_anterior,
       case when p.avaluo_total_anterior > p.avaluo_exento_anterior_ajustado then 1 else 0 end as afecto_anterior,
       p.avaluo_exento_comuna_anterior,
       p.avaluo_exento_factor_anterior,
       p.avaluo_exento_partes_anterior,
       p.avaluo_exento_habita_anterior,
       p.avaluo_exento_anterior_ajustado,
       p.avaluo_lineas_terreno,
       p.avaluo_lineas_construccion,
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
  left join rol_cambio_comuna rcc on rcc.rol_cnp = p.rol
  left join sim_linea lt
        on lt.id_simulacion = p.id_simulacion
       and lt.rol = p.rol
       and lt.tipo in ('TA','TN')
  left join comuna c on c.cod_comuna = coalesce(rcc.cod_comuna_actual, p.cod_comuna)
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = p.cod_destino
  left join exencion e1 on e1.cod_exencion = p.cod_exencion1
  left join exencion e2 on e2.cod_exencion = p.cod_exencion2
 -- where p.id_simulacion = 14
 group by p.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')),
       coalesce(rcc.rol_actual, p.rol),
       p.rol,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional,
       p.manzana,
       p.num_predio,
       p.cod_destino,
       d.descripcion,
       p.superficie,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       p.factor_exencion,
       p.cod_exencion,
       p.tasa_menor_anterior,
       p.tasa_mayor_anterior,
       p.tasa_menor,
       p.tasa_mayor,
       p.avaluo_total_anterior,
       p.avaluo_exento_anterior,
       p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado,
       case when p.avaluo_total_anterior > p.avaluo_exento_anterior_ajustado then 1 else 0 end,
       p.avaluo_exento_comuna_anterior,
       p.avaluo_exento_factor_anterior,
       p.avaluo_exento_partes_anterior,
       p.avaluo_exento_habita_anterior,
       p.avaluo_exento_anterior_ajustado,
       p.avaluo_lineas_terreno,
       p.avaluo_lineas_construccion,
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
       p.cuota_sin_benef_alza_gradual;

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

