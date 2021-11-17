use avaluo;

/* drop views */

drop view if exists v_detalle_construccion cascade;
drop view if exists v_detalle_terreno cascade;
drop view if exists v_detalle_predio cascade;
drop view if exists v_linea_cia cascade;
drop view if exists v_linea_tia cascade;
drop view if exists v_resumen_construccion cascade;
drop view if exists v_resumen_terreno cascade;
drop view if exists v_predio_ia cascade;
drop view if exists v_resumen_predio cascade;

/* create views */

create view v_linea_cia as
select 17 as id_simulacion_i,
       30 as id_simulacion_a,
       li.rol,
       p.rol_actual,
       li.tipo,
       li.num_linea,
       la.cod_comuna,
       coalesce(li.cod_ah, '-') ah_i,
       coalesce(la.cod_ah, '-') ah_a,
       case when li.factor_depreciacion = 0 then 1 else li.factor_depreciacion end f_depreciacion_i,
       la.factor_depreciacion f_depreciacion_a,
       case when li.factor_guia_comercial = 0 then 1 else li.factor_guia_comercial end f_guia_comercial_i,
       la.factor_guia_comercial f_guia_comercial_a,
       case when li.factor_corrector_comercial = 0 then 1 else li.factor_corrector_comercial end f_corrector_comercial_i,
       la.factor_corrector_comercial f_corrector_comercial_a,
       case when li.factor_comunal = 0 then 1 else li.factor_comunal end f_comunal_i,
       la.factor_comunal f_comunal_a,
       case when li.factor_otros = 0 then 1 else li.factor_otros end f_otros_i,
       la.factor_otros f_otros_a,
       case when li.factor_condicion = 0 then 1 else li.factor_condicion end f_condicion_i,
       la.factor_condicion f_condicion_a,
       li.cod_condicion cod_condicion_i,
       la.cod_condicion cod_condicion_a,
       coalesce(li.avaluo, 0) avaluo_i,
       coalesce(la.avaluo, 0) avaluo_a
  from sim_linea li
  join sim_linea la
        on la.id_simulacion = 30
       and la.rol = li.rol
       and la.tipo = 'CO'
       and la.num_linea = li.num_linea 
  join sim_predio p
        on p.id_simulacion = la.id_simulacion
       and p.rol = li.rol
 where li.id_simulacion = 17
   and li.tipo = 'CO';

create view v_linea_tia as
select 17 as id_simulacion_i,
       30 as id_simulacion_a,
       li.rol,
       p.rol_actual,
       li.tipo,
       li.num_linea,
       la.cod_comuna,
       coalesce(li.cod_ah, '-') ah_i,
       coalesce(la.cod_ah, '-') ah_a,
       case when li.factor_altura = 0 then 1 else li.factor_altura end f_altura_i,
       la.factor_altura f_altura_a,
       case when li.factor_comuna_ah = 0 then 1 else li.factor_comuna_ah end f_comuna_ah_i,
       la.factor_comuna_ah f_comuna_ah_a,
       case when li.factor_excepcion = 0 then 1 else li.factor_excepcion end f_excepcion_i,
       la.factor_excepcion f_excepcion_a,
       case when li.factor_frente_fondo = 0 then 1 else li.factor_frente_fondo end f_frente_fondo_i,
       la.factor_frente_fondo f_frente_fondo_a,
       case when li.factor_guia_terreno = 0 then 1 else li.factor_guia_terreno end f_guia_terreno_i,
       la.factor_guia_terreno f_guia_terreno_a,
       case when li.factor_superficie = 0 then 1 else li.factor_superficie end f_superficie_i,
       la.factor_superficie f_superficie_a,
       coalesce(li.avaluo, 0) avaluo_i,
       coalesce(la.avaluo, 0) avaluo_a
  from sim_linea li
  join sim_linea la
        on la.id_simulacion = 30
       and la.rol = li.rol
       and la.tipo in ('TA','TN')
       and la.num_linea = li.num_linea 
  join sim_predio p
        on p.id_simulacion = la.id_simulacion
       and p.rol = li.rol
 where li.id_simulacion = 17
   and li.tipo in ('TA','TN');

create view v_resumen_construccion as
select sum(case when f_depreciacion_i = f_depreciacion_a then 1 else 0 end) f_depreciacion_ok,
       sum(case when f_depreciacion_i = f_depreciacion_a then 0 else 1 end) f_depreciacion_dif,
       sum(case when f_guia_comercial_i = f_guia_comercial_a then 1 else 0 end) f_guia_comercial_ok,
       sum(case when f_guia_comercial_i = f_guia_comercial_a then 0 else 1 end) f_guia_comercial_dif,
       sum(case when f_corrector_comercial_i = f_corrector_comercial_a then 1 else 0 end) f_corrector_comercial_ok,
       sum(case when f_corrector_comercial_i = f_corrector_comercial_a then 0 else 1 end) f_corrector_comercial_dif,
       sum(case when f_comunal_i = f_comunal_a then 1 else 0 end) f_comunal_ok,
       sum(case when f_comunal_i = f_comunal_a then 0 else 1 end) f_comunal_dif,
       sum(case when f_otros_i = f_otros_a then 1 else 0 end) f_otros_ok,
       sum(case when f_otros_i = f_otros_a then 0 else 1 end) f_otros_dif,
       sum(case when cod_condicion_i = cod_condicion_a then 1 else 0 end) f_condicion_ok,
       sum(case when cod_condicion_i = cod_condicion_a then 0 else 1 end) f_condicion_dif,
       sum(case when avaluo_i = avaluo_a then 1 else 0 end) avaluo_ok,
       sum(case when avaluo_i = avaluo_a then 0 else 1 end) avaluo_dif,
       sum(case when abs(avaluo_a - avaluo_i) / avaluo_i <= 0.0001 then 1 else 0 end) avaluo_ok_2,
       sum(case when abs(avaluo_a - avaluo_i) / avaluo_i <= 0.0001 then 0 else 1 end) avaluo_dif_2,
       sum(avaluo_a) avaluo_a,
       sum(avaluo_i) avaluo_i
  from v_linea_cia;

create view v_resumen_terreno as
select sum(case when ah_i = ah_a then 1 else 0 end) ah_ok,
       sum(case when ah_i = ah_a then 0 else 1 end) ah_dif,
       sum(case when f_altura_i = f_altura_a then 1 else 0 end) f_altura_ok,
       sum(case when f_altura_i = f_altura_a then 0 else 1 end) f_altura_dif,
       sum(case when f_comuna_ah_i = f_comuna_ah_a then 1 else 0 end) f_comuna_ah_ok,
       sum(case when f_comuna_ah_i = f_comuna_ah_a then 0 else 1 end) f_comuna_ah_dif,
       sum(case when f_excepcion_i = f_excepcion_a then 1 else 0 end) f_excepcion_ok,
       sum(case when f_excepcion_i = f_excepcion_a then 0 else 1 end) f_excepcion_dif,
       sum(case when f_frente_fondo_i = f_frente_fondo_a then 1 else 0 end) f_frente_fondo_ok,
       sum(case when f_frente_fondo_i = f_frente_fondo_a then 0 else 1 end) f_frente_fondo_dif,
       sum(case when f_guia_terreno_i = f_guia_terreno_a then 1 else 0 end) f_guia_terreno_ok,
       sum(case when f_guia_terreno_i = f_guia_terreno_a then 0 else 1 end) f_guia_terreno_dif,
       sum(case when f_superficie_i = f_superficie_a then 1 else 0 end) f_superficie_ok,
       sum(case when f_superficie_i = f_superficie_a then 0 else 1 end) f_superficie_dif,
       sum(case when avaluo_i = avaluo_a then 1 else 0 end) avaluo_ok,
       sum(case when avaluo_i = avaluo_a then 0 else 1 end) avaluo_dif,
       sum(case when abs(avaluo_a - avaluo_i) / avaluo_i <= 0.0001 then 1 else 0 end) avaluo_ok_2,
       sum(case when abs(avaluo_a - avaluo_i) / avaluo_i >  0.0001 then 1 else 0 end) avaluo_dif_2,
       sum(avaluo_a) avaluo_a,
       sum(avaluo_i) avaluo_i
  from v_linea_tia;

create view v_detalle_construccion as
select l.rol,
       -- v.rol_actual,
       l.num_linea,
       l.superficie,
       l.factor_depreciacion,
       l.factor_guia_comercial,
       l.factor_corrector_comercial,
       l.factor_comunal,
       l.factor_otros,
       l.cod_condicion,
       l.factor_condicion,
       cal.cod_clase,
       cal.calidad,
       cal.valor_uf,
       s.factor_linea_construccion,
       s.uf,
       null valor_unitario,
       null avaluo,
       v.avaluo_a,
       v.avaluo_i
  from v_linea_cia v
  join simulacion s
        on s.id = 30
  join sim_linea l
        on l.id_simulacion = s.id
       and l.rol = v.rol
       and l.tipo_construccion = 1
       and l.num_linea = v.num_linea
  join sim_predio pre
        on pre.id_simulacion = l.id_simulacion
       and pre.rol = l.rol
  join calidad cal
        on cal.id_simulacion = l.id_simulacion
       and cal.cod_clase = l.cod_clase
       and cal.calidad = l.calidad
 /* where v.f_depreciacion_i = v.f_depreciacion_a
   and v.avaluo_i != v.avaluo_a */
 order by 1, 2;

create view v_detalle_terreno as
select l.rol,
       -- v.rol_actual,
       l.num_linea,
       l.superficie,
       l.factor_frente_fondo,
       l.factor_superficie,
       l.factor_altura,
       l.factor_excepcion,
       l.factor_guia_terreno,
       null factor_terreno,
       l.cod_ah,
       aho.valor_uf,
       aho.factor factor_comuna_ah,
       s.factor_linea_terreno,
       s.uf,
       null valor_unitario,
       null avaluo,
       v.avaluo_a,
       v.avaluo_i
  from v_linea_tia v
  join simulacion s
        on s.id = 30
  join sim_linea l
        on l.id_simulacion = s.id
       and l.rol = v.rol
       and l.tipo_terreno = 1
       and l.num_linea = v.num_linea
  join sim_predio pre
        on pre.id_simulacion = l.id_simulacion
       and pre.rol = l.rol
  left join area_homogenea aho
        on aho.id_simulacion = l.id_simulacion
       and aho.cod_comuna = pre.cod_comuna_actual
       and aho.cod_ah = l.cod_ah
 /* where v.ah_i = v.ah_a
   and v.f_altura_i = v.f_altura_a
   and v.f_excepcion_i = v.f_excepcion_a
   and v.f_frente_fondo_i = v.f_frente_fondo_a
   and v.f_superficie_i = v.f_superficie_a
   and v.avaluo_i != v.avaluo_a */
 order by 1, 2;

create view v_predio_ia as
select pi.rol,
       pi.tipo tipo_i,
       pa.tipo tipo_a,
       pi.superficie superficie_i,
       pa.superficie superficie_a,
       pi.ano_vigencia_desde ano_vigencia_desde_i,
       pa.ano_vigencia_desde ano_vigencia_desde_a,
       pi.ano_vigencia_hasta ano_vigencia_hasta_i,
       pa.ano_vigencia_hasta ano_vigencia_hasta_a,
       pi.piso_maximo piso_maximo_i,
       pa.piso_maximo piso_maximo_a,
       pi.factor_exencion factor_exencion_i,
       pa.factor_exencion factor_exencion_a,
       pi.cod_exencion cod_exencion_i,
       pa.cod_exencion cod_exencion_a,
       pi.tasa_menor_anterior tasa_menor_anterior_i,
       pa.tasa_menor_anterior tasa_menor_anterior_a,
       pi.tasa_mayor_anterior tasa_mayor_anterior_i,
       pa.tasa_mayor_anterior tasa_mayor_anterior_a,
       pi.tasa_menor tasa_menor_i,
       pa.tasa_menor tasa_menor_a,
       pi.tasa_mayor tasa_mayor_i,
       pa.tasa_mayor tasa_mayor_a,
       pi.avaluo_total_anterior avaluo_total_anterior_i,
       pa.avaluo_total_anterior avaluo_total_anterior_a,
       pi.avaluo_exento_anterior avaluo_exento_anterior_i,
       pa.avaluo_exento_anterior avaluo_exento_anterior_a,
       pi.avaluo_exento_comuna_anterior avaluo_exento_comuna_anterior_i,
       pa.avaluo_exento_comuna_anterior avaluo_exento_comuna_anterior_a,
       pi.avaluo_exento_factor_anterior avaluo_exento_factor_anterior_i,
       pa.avaluo_exento_factor_anterior avaluo_exento_factor_anterior_a,
       pi.avaluo_exento_partes_anterior avaluo_exento_partes_anterior_i,
       pa.avaluo_exento_partes_anterior avaluo_exento_partes_anterior_a,
       pi.avaluo_exento_habita_anterior avaluo_exento_habita_anterior_i,
       pa.avaluo_exento_habita_anterior avaluo_exento_habita_anterior_a,
       pi.avaluo_exento_anterior_ajustado avaluo_exento_anterior_ajustado_i,
       pa.avaluo_exento_anterior_ajustado avaluo_exento_anterior_ajustado_a,
       pi.avaluo_lineas_terreno avaluo_terreno_i,
       pa.avaluo_lineas_terreno avaluo_terreno_a,
       pi.avaluo_lineas_construccion avaluo_construccion_i,
       pa.avaluo_lineas_construccion avaluo_construccion_a,
       pi.avaluo_global avaluo_global_i,
       pa.avaluo_global avaluo_global_a,
       pi.factor_avaluo_global factor_avaluo_global_i,
       pa.factor_avaluo_global factor_avaluo_global_a,
       pi.avaluo_partes avaluo_partes_i,
       pa.avaluo_partes avaluo_partes_a,
       pi.avaluo_bienes_comunes avaluo_bienes_comunes_i,
       pa.avaluo_bienes_comunes avaluo_bienes_comunes_a,
       pi.avaluo_total avaluo_total_i,
       pa.avaluo_total avaluo_total_a,
       pi.avaluo_exento_comuna avaluo_exento_comuna_i,
       pa.avaluo_exento_comuna avaluo_exento_comuna_a,
       pi.avaluo_exento_factor avaluo_exento_factor_i,
       pa.avaluo_exento_factor avaluo_exento_factor_a,
       pi.avaluo_exento_partes avaluo_exento_partes_i,
       pa.avaluo_exento_partes avaluo_exento_partes_a,
       pi.avaluo_exento_habitacional avaluo_exento_habitacional_i,
       pa.avaluo_exento_habitacional avaluo_exento_habitacional_a,
       pi.avaluo_exento avaluo_exento_i,
       pa.avaluo_exento avaluo_exento_a,
       pi.avaluo_afecto avaluo_afecto_i,
       pa.avaluo_afecto avaluo_afecto_a,
       pi.afecto afecto_i,
       pa.afecto afecto_a,
       pi.hay_reavaluo hay_reavaluo_i,
       pa.hay_reavaluo hay_reavaluo_a,
       pi.hay_sobretasa hay_sobretasa_i,
       pa.hay_sobretasa hay_sobretasa_a,
       pi.cuota_comparacion cuota_comparacion_i,
       pa.cuota_comparacion cuota_comparacion_a,
       pi.cuota_base cuota_base_i,
       pa.cuota_base cuota_base_a,
       pi.cuota_sin_benef_alza_gradual cuota_sin_benef_alza_gradual_i,
       pa.cuota_sin_benef_alza_gradual cuota_sin_benef_alza_gradual_a
  from sim_predio pi
  join sim_predio pa
        on pa.id_simulacion = 30
       and pa.rol = pi.rol
 where pi.id_simulacion = 17;

create view v_resumen_predio as
select sum(case when avaluo_total_i = avaluo_total_a then 1 else 0 end) avaluo_total_ok,
       sum(case when avaluo_total_i = avaluo_total_a then 0 else 1 end) avaluo_total_dif,
       sum(case when abs(avaluo_total_a - avaluo_total_i) / avaluo_total_i <= 0.0001 then 1 else 0 end) avaluo_ok_2,
       sum(case when abs(avaluo_total_a - avaluo_total_i) / avaluo_total_i <= 0.0001 then 0 else 1 end) avaluo_dif_2,
       sum(case when avaluo_exento_i = avaluo_exento_a then 1 else 0 end) avaluo_exento_ok,
       sum(case when avaluo_exento_i = avaluo_exento_a then 0 else 1 end) avaluo_exento_dif,
       sum(case when avaluo_exento_i = 0 and avaluo_exento_a = 0 then 1
                when avaluo_exento_i = 0 then 0
                when abs(avaluo_exento_a - avaluo_exento_i) / avaluo_exento_i <= 0.0001 then 1 
                else 0 end) avaluo_exento_ok_2,
       sum(case when avaluo_exento_i = 0 and avaluo_exento_a = 0 then 0
                when avaluo_exento_i = 0 then 1
                when abs(avaluo_exento_a - avaluo_exento_i) / avaluo_exento_i <= 0.0001 then 0
                else 1 end) avaluo_exento_dif_2,
       sum(avaluo_total_a) avaluo_total_a,
       sum(avaluo_total_i) avaluo_total_i,
       sum(avaluo_exento_a) avaluo_exento_a,
       sum(avaluo_exento_i) avaluo_exento_i
  from v_predio_ia p
  left join sim_linea_comp l
        on l.id_simulacion_1 = 17
       and l.id_simulacion_2 = 30 
       and l.rol = p.rol
       and l.factores_iguales = 0
 where l.rol is null;

create view v_detalle_predio as
select p.rol,
       p.tipo_a,
       p.avaluo_terreno_i,
       p.avaluo_terreno_a,
       p.avaluo_construccion_i,
       p.avaluo_construccion_a,
       p.avaluo_global_a,
       p.avaluo_total_i,
       p.avaluo_total_a,
       abs(p.avaluo_total_a - p.avaluo_total_i) / p.avaluo_total_i as dif_avaluo,
       p.avaluo_exento_i,
       p.avaluo_exento_a,
       case when p.avaluo_exento_i > 0 
           then abs(p.avaluo_exento_a - p.avaluo_exento_i) / p.avaluo_exento_i 
           else null 
	   end as dif_exencion
  from v_predio_ia p
  left join sim_linea_comp l
        on l.id_simulacion_1 = 17
       and l.id_simulacion_2 = 30 
       and l.rol = p.rol
       and l.factores_iguales = 0
 where l.rol is null
   and abs(p.avaluo_total_a - p.avaluo_total_i) / p.avaluo_total_i > 0.0001
 order by abs(p.avaluo_total_a - p.avaluo_total_i) / p.avaluo_total_i desc;