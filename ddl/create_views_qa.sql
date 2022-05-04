use avaluo;

/* drop views */

drop view if exists v_avaluo_total_lineas cascade;
drop view if exists v_avaluo_total_lineas_factores_iguales cascade;
drop view if exists v_detalle_construccion cascade;
drop view if exists v_detalle_terreno cascade;
drop view if exists v_detalle_predio cascade;
drop view if exists v_dif_contribuciones_200 cascade;
drop view if exists v_dif_contribuciones_200_ct cascade;
drop view if exists v_dif_contribuciones_ord2_200 cascade;
drop view if exists v_dif_exencion_200 cascade;
drop view if exists v_dif_exencion_iquique_200 cascade;
drop view if exists v_dif_predios_200 cascade;
drop view if exists v_equ_contribuciones_200 cascade;
drop view if exists v_linea_cia cascade;
drop view if exists v_linea_tia cascade;
drop view if exists v_resumen_construccion cascade;
drop view if exists v_resumen_terreno cascade;
drop view if exists v_predio_ia cascade;
drop view if exists v_predio_ia_factores_iguales cascade;
drop view if exists v_resumen_predio cascade;
drop view if exists v_resumen_predio_factores_iguales cascade;
drop view if exists v_resumen_contrib cascade;
drop view if exists v_resumen_contrib_factores_iguales cascade;

/* create views */

create view v_linea_cia as
select 40 as id_simulacion_i,
       42 as id_simulacion_a,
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
        on la.id_simulacion = 42
       and la.rol = li.rol
       and la.tipo = 'CO'
       and la.num_linea = li.num_linea 
  join sim_predio p
        on p.id_simulacion = la.id_simulacion
       and p.rol = li.rol
 where li.id_simulacion = 40
   and li.tipo = 'CO';

create view v_linea_tia as
select 40 as id_simulacion_i,
       42 as id_simulacion_a,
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
        on la.id_simulacion = 42
       and la.rol = li.rol
       and la.tipo in ('TA','TN')
       and la.num_linea = li.num_linea 
  join sim_predio p
        on p.id_simulacion = la.id_simulacion
       and p.rol = li.rol
 where li.id_simulacion = 40
   and li.tipo in ('TA','TN');

create view v_resumen_construccion as
select count(*) num_lineas,
       avg(id_simulacion_1) id_simulacion_1,
       avg(id_simulacion_2) id_simulacion_2,
       sum(case when factor_depreciacion_1 = factor_depreciacion_2 then 1 else 0 end) factor_depreciacion_ok,
       sum(case when factor_depreciacion_1 = factor_depreciacion_2 then 0 else 1 end) factor_depreciacion_dif,
       sum(case when factor_guia_comercial_1 = factor_guia_comercial_2 then 1 else 0 end) factor_guia_comercial_ok,
       sum(case when factor_guia_comercial_1 = factor_guia_comercial_2 then 0 else 1 end) factor_guia_comercial_dif,
       sum(case when factor_corrector_comercial_1 = factor_corrector_comercial_2 then 1 else 0 end) factor_corrector_comercial_ok,
       sum(case when factor_corrector_comercial_1 = factor_corrector_comercial_2 then 0 else 1 end) factor_corrector_comercial_dif,
       sum(case when factor_comunal_1 = factor_comunal_2 then 1 else 0 end) factor_comunal_ok,
       sum(case when factor_comunal_1 = factor_comunal_2 then 0 else 1 end) factor_comunal_dif,
       sum(case when factor_otros_1 = factor_otros_2 then 1 else 0 end) factor_otros_ok,
       sum(case when factor_otros_1 = factor_otros_2 then 0 else 1 end) factor_otros_dif,
       sum(case when coalesce(cod_condicion_1, '-') = coalesce(cod_condicion_2, '-') then 1 else 0 end) factor_condicion_ok,
       sum(case when coalesce(cod_condicion_1, '-') = coalesce(cod_condicion_2, '-') then 0 else 1 end) factor_condicion_dif,
       sum(factores_construccion_iguales) factores_construccion_ok,
       sum(mod(factores_construccion_iguales + 1, 2)) factores_construccion_dif,
       sum(case when avaluo_1 = avaluo_2 then 1 else 0 end) avaluo_ok,
       sum(case when avaluo_1 = avaluo_2 then 0 else 1 end) avaluo_dif,
       sum(case when abs(avaluo_2 - avaluo_1) / avaluo_1 <= 0.0001 then 1 else 0 end) avaluo_ok_0001,
       sum(case when abs(avaluo_2 - avaluo_1) / avaluo_1 <= 0.0001 then 0 else 1 end) avaluo_dif_0001,
       sum(case when substr(rol, 11, 5) < '70000' then avaluo_1 else 0 end) avaluo_1,
       sum(case when substr(rol, 11, 5) < '70000' then avaluo_2 else 0 end) avaluo_2,
       sum(case when substr(rol, 11, 5) < '70000' and factores_construccion_iguales = 1 then avaluo_1 else 0 end) avaluo_1_factores_ok,
       sum(case when substr(rol, 11, 5) < '70000' and factores_construccion_iguales = 1 then avaluo_2 else 0 end) avaluo_2_factores_ok
  from sim_linea_comp
 where tipo_construccion = 1;

create view v_avaluo_total_lineas as
select id_simulacion,
       tipo,
       count(*),
       sum(avaluo)
  from sim_linea
 group by id_simulacion,
       tipo
 order by 1, 2;

create view v_avaluo_total_lineas_factores_iguales as
select l.id_simulacion,
       l.tipo,
       count(*),
       sum(l.avaluo)
  from sim_linea l
  left join sim_linea_comp c
        on c.rol = l.rol
       and c.tipo = l.tipo
       and c.num_linea = l.num_linea
 where c.rol is null 
 group by l.id_simulacion,
       l.tipo
 order by 1, 2;
 
create view v_resumen_terreno as
select count(*) num_lineas,
       avg(id_simulacion_1) id_simulacion_1,
       avg(id_simulacion_2) id_simulacion_2,
       sum(case when coalesce(cod_ah_1, '-') = coalesce(cod_ah_2, '-') then 1 else 0 end) ah_ok,
       sum(case when coalesce(cod_ah_1, '-') = coalesce(cod_ah_2, '-') then 0 else 1 end) ah_dif,
       sum(case when factor_altura_1 = factor_altura_2 then 1 else 0 end) factor_altura_ok,
       sum(case when factor_altura_1 = factor_altura_2 then 0 else 1 end) factor_altura_dif,
       sum(case when factor_comuna_ah_1 = factor_comuna_ah_2 or cod_ah_1 is null then 1 else 0 end) factor_comuna_ah_ok,
       sum(case when factor_comuna_ah_1 = factor_comuna_ah_2 or cod_ah_1 is null then 0 else 1 end) factor_comuna_ah_dif,
       sum(case when factor_excepcion_1 = factor_excepcion_2 then 1 else 0 end) factor_excepcion_ok,
       sum(case when factor_excepcion_1 = factor_excepcion_2 then 0 else 1 end) factor_excepcion_dif,
       sum(case when factor_frente_fondo_1 = factor_frente_fondo_2 then 1 else 0 end) factor_frente_fondo_ok,
       sum(case when factor_frente_fondo_1 = factor_frente_fondo_2 then 0 else 1 end) factor_frente_fondo_dif,
       sum(case when factor_guia_terreno_1 = factor_guia_terreno_2 then 1 else 0 end) factor_guia_terreno_ok,
       sum(case when factor_guia_terreno_1 = factor_guia_terreno_2 then 0 else 1 end) factor_guia_terreno_dif,
       sum(case when factor_superficie_1 = factor_superficie_2 then 1 else 0 end) factor_superficie_ok,
       sum(case when factor_superficie_1 = factor_superficie_2 then 0 else 1 end) factor_superficie_dif,
       sum(factores_terreno_iguales) factores_terreno_ok,
       sum(mod(factores_terreno_iguales + 1, 2)) factores_terreno_dif,
       sum(case when avaluo_1 = avaluo_2 then 1 else 0 end) avaluo_ok,
       sum(case when avaluo_1 = avaluo_2 then 0 else 1 end) avaluo_dif,
       sum(case when abs(avaluo_2 - avaluo_1) / avaluo_1 <= 0.0001 then 1 else 0 end) avaluo_ok_0001,
       sum(case when abs(avaluo_2 - avaluo_1) / avaluo_1 >  0.0001 then 1 else 0 end) avaluo_dif_0001,
       sum(case when substr(rol, 11, 5) < '70000' then avaluo_1 else 0 end) avaluo_1,
       sum(case when substr(rol, 11, 5) < '70000' then avaluo_2 else 0 end) avaluo_2,
       sum(case when substr(rol, 11, 5) < '70000' and factores_terreno_iguales = 1 then avaluo_1 else 0 end) avaluo_1_factores_ok,
       sum(case when substr(rol, 11, 5) < '70000' and factores_terreno_iguales = 1 then avaluo_2 else 0 end) avaluo_2_factores_ok
  from sim_linea_comp
 where tipo_terreno = 1;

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
        on s.id = 42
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
        on s.id = 42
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
        on pa.id_simulacion = 42
       and pa.rol = pi.rol
 where pi.id_simulacion = 40;

create view v_predio_ia_factores_iguales as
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
        on pa.id_simulacion = 42
       and pa.rol = pi.rol
  left join sim_linea_comp l
        on l.rol = pa.rol
       and l.factores_iguales = 0
       --  on l.id_simulacion_1 = 42 (comentamos para no enredarnos con el orden, asumimos que es lo unico cargado)
       -- and l.id_simulacion_2 = 40
 where pi.id_simulacion = 40
   and l.rol is null;

create view v_resumen_predio as
select sum(case when avaluo_total_i = avaluo_total_a then 1 else 0 end) num_predios_avaluo_ok,
       sum(case when avaluo_total_i = avaluo_total_a then 0 else 1 end) num_predios_avaluo_dif,
       sum(case when abs(avaluo_total_a - avaluo_total_i) / avaluo_total_i <= 0.0001 then 1 else 0 end) num_predios_avaluo_ok_0001,
       sum(case when abs(avaluo_total_a - avaluo_total_i) / avaluo_total_i <= 0.0001 then 0 else 1 end) num_predios_avaluo_dif_0001,
       sum(case when avaluo_exento_i = avaluo_exento_a then 1 else 0 end) num_predios_avaluo_exento_ok,
       sum(case when avaluo_exento_i = avaluo_exento_a then 0 else 1 end) num_predios_avaluo_exento_dif,
       sum(case when avaluo_exento_i = 0 and avaluo_exento_a = 0 then 1
                when avaluo_exento_i = 0 then 0
                when abs(avaluo_exento_a - avaluo_exento_i) / avaluo_exento_i <= 0.0001 then 1 
                else 0 end) num_predios_avaluo_exento_ok_0001,
       sum(case when avaluo_exento_i = 0 and avaluo_exento_a = 0 then 0
                when avaluo_exento_i = 0 then 1
                when abs(avaluo_exento_a - avaluo_exento_i) / avaluo_exento_i <= 0.0001 then 0
                else 1 end) num_predios_avaluo_exento_dif_0001,
       sum(avaluo_total_a) avaluo_total_a,
       sum(avaluo_total_i) avaluo_total_i,
       sum(avaluo_exento_a) avaluo_exento_a,
       sum(avaluo_exento_i) avaluo_exento_i
  from v_predio_ia p
 where p.tipo_a not in ('BC', 'PA');

/*
select count(*)
  from sim_predio pi
  join sim_predio pa
        on pa.id_simulacion = 42
       and pa.rol = pi.rol
 where pi.id_simulacion = 40
   and not (abs(pa.avaluo_exento - pi.avaluo_exento) / pi.avaluo_exento <= 0.0001 or
       pa.avaluo_exento = pi.avaluo_exento
       );
*/

create view v_resumen_predio_factores_iguales as
select sum(case when avaluo_total_i = avaluo_total_a then 1 else 0 end) num_predios_avaluo_ok,
       sum(case when abs(avaluo_total_a - avaluo_total_i) / avaluo_total_i <= 0.0001 then 1 else 0 end) num_predios_avaluo_ok_0001,
       sum(case when avaluo_total_i = avaluo_total_a then 0 else 1 end) num_predios_avaluo_dif,
       sum(case when abs(avaluo_total_a - avaluo_total_i) / avaluo_total_i <= 0.0001 then 0 else 1 end) num_predios_avaluo_dif_0001,
       sum(case when avaluo_exento_i = avaluo_exento_a then 1 else 0 end) num_predios_avaluo_exento_ok,
       sum(case when avaluo_exento_i = 0 and avaluo_exento_a = 0 then 1
                when avaluo_exento_i = 0 then 0
                when abs(avaluo_exento_a - avaluo_exento_i) / avaluo_exento_i <= 0.0001 then 1 
                else 0 end) num_predios_avaluo_exento_ok_0001,
       sum(case when avaluo_exento_i = avaluo_exento_a then 0 else 1 end) num_predios_avaluo_exento_dif,
       sum(case when avaluo_exento_i = 0 and avaluo_exento_a = 0 then 0
                when avaluo_exento_i = 0 then 1
                when abs(avaluo_exento_a - avaluo_exento_i) / avaluo_exento_i <= 0.0001 then 0
                else 1 end) num_predios_avaluo_exento_dif_0001,
       sum(avaluo_total_a) avaluo_total_a,
       sum(avaluo_total_i) avaluo_total_i,
       sum(avaluo_exento_a) avaluo_exento_a,
       sum(avaluo_exento_i) avaluo_exento_i
  from v_predio_ia_factores_iguales p
 where p.tipo_a not in ('BC', 'PA');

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
        on l.id_simulacion_1 = 42
       and l.id_simulacion_2 = 40
       and l.rol = p.rol
       and l.factores_iguales = 0
 where l.rol is null
   and abs(p.avaluo_total_a - p.avaluo_total_i) / p.avaluo_total_i > 0.0001
 order by abs(p.avaluo_total_a - p.avaluo_total_i) / p.avaluo_total_i desc;
 
create view v_resumen_contrib as
select sum(case when a.cuota1 = i.cuota1 then 1 else 0 end) num_predios_cuota1_ok,
       sum(case when abs(a.cuota1 - i.cuota1) / greatest(coalesce(i.cuota1, a.cuota1), 1) <= 0.0001 then 1 else 0 end) num_predios_cuota1_ok_0001,
       sum(case when a.cuota1 = i.cuota1 then 0 else 1 end) num_predios_cuota1_dif,
       sum(case when abs(a.cuota1 - i.cuota1) / greatest(coalesce(i.cuota1, a.cuota1), 1) <= 0.0001 then 0 else 1 end) num_predios_cuota1_dif_0001,
       0 as error_exacto_1,
       0 as error_tolerancia_1,
       sum(case when a.cuota2 = i.cuota2 then 1 else 0 end) num_predios_cuota2_ok,
       sum(case when abs(a.cuota2 - i.cuota2) / greatest(coalesce(i.cuota2, a.cuota2), 1) <= 0.0001 then 1 else 0 end) num_predios_cuota2_ok_0001,
       sum(case when a.cuota2 = i.cuota2 then 0 else 1 end) num_predios_cuota2_dif,
       sum(case when abs(a.cuota2 - i.cuota2) / greatest(coalesce(i.cuota2, a.cuota2), 1) <= 0.0001 then 0 else 1 end) num_predios_cuota2_dif_0001,
       0 as error_exacto_2,
       0 as error_tolerancia_2,
       sum(a.cuota1) cuota1_a,
       sum(i.cuota1) cuota1_i,
       0 as dif_1,
       sum(a.cuota2) cuota2_a,
       sum(i.cuota2) cuota2_i,
       0 as dif_2
  from sim_contribuciones2 a
  join sim_predio p
        on p.id_simulacion = 42
       and p.rol = a.rol
       and p.tipo not in ('BC', 'PA')
  left join sim_contribuciones2 i
        on i.id_simulacion = 40
       and i.rol = a.rol
 where a.id_simulacion = 42;

create view v_resumen_contrib_factores_iguales as
select sum(case when a.cuota1 = i.cuota1 then 1 else 0 end) num_predios_cuota1_ok,
       sum(case when abs(a.cuota1 - i.cuota1) / greatest(coalesce(i.cuota1, a.cuota1), 1) <= 0.0001 then 1 else 0 end) num_predios_cuota1_ok_0001,
       sum(case when a.cuota1 = i.cuota1 then 0 else 1 end) num_predios_cuota1_dif,
       sum(case when abs(a.cuota1 - i.cuota1) / greatest(coalesce(i.cuota1, a.cuota1), 1) <= 0.0001 then 0 else 1 end) num_predios_cuota1_dif_0001,
       0 as error_exacto_1,
       0 as error_tolerancia_1,
       sum(case when a.cuota2 = i.cuota2 then 1 else 0 end) num_predios_cuota2_ok,
       sum(case when abs(a.cuota2 - i.cuota2) / greatest(coalesce(i.cuota2, a.cuota2), 1) <= 0.0001 then 1 else 0 end) num_predios_cuota2_ok_0001,
       sum(case when a.cuota2 = i.cuota2 then 0 else 1 end) num_predios_cuota2_dif,
       sum(case when abs(a.cuota2 - i.cuota2) / greatest(coalesce(i.cuota2, a.cuota2), 1) <= 0.0001 then 0 else 1 end) num_predios_cuota2_dif_0001,
       0 as error_exacto_2,
       0 as error_tolerancia_2,
       sum(a.cuota1) cuota1_a,
       sum(i.cuota1) cuota1_i,
       0 as dif_1,
       sum(a.cuota2) cuota2_a,
       sum(i.cuota2) cuota2_i,
       0 as dif_2
  from sim_contribuciones2 a
  join sim_predio p
        on p.id_simulacion = 42
       and p.rol = a.rol
       and p.tipo not in ('BC', 'PA')
  left join sim_contribuciones2 i
        on i.id_simulacion = 40
       and i.rol = a.rol
  left join sim_linea_comp l
        on l.id_simulacion_1 = 40
       and l.id_simulacion_2 = 42
       and l.rol = p.rol
       and l.factores_iguales = 0
 where a.id_simulacion = 42
   and l.rol is null;
 
create view v_dif_predios_200 as
select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.avaluo_lineas_terreno av_terreno_a,
       i.avaluo_lineas_terreno av_terreno_i,
       a.avaluo_lineas_construccion av_construccion_a,
       i.avaluo_lineas_construccion av_construccion_i,
       a.avaluo_global av_global_a,
       i.avaluo_global av_global_i,
       a.factor_avaluo_global factor_av_global_a,
       i.factor_avaluo_global factor_av_global_i,
       a.avaluo_partes av_partes_a,
       i.avaluo_partes av_partes_i,
       coalesce(abc.rol, '') rol_bien_comun,
       coalesce(pbc.factor_prorrateo, '') factor_prorrateo,
       coalesce(abc.avaluo_total, 0) avaluo_bien_comun_a,
       coalesce(ibc.avaluo_total, 0) avaluo_bien_comun_i,
       0 as bc_prorrateado,
       0 as bc_acumulado,
       a.avaluo_bienes_comunes av_bienes_comunes_a,
       i.avaluo_bienes_comunes av_bienes_comunes_i,
       coalesce(a.avaluo_total_externo, '') av_externo_a,
       coalesce(i.avaluo_total_externo, '') av_externo_i,
       0 as av_total_calc,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       coalesce(a.avaluo_total, 0) - coalesce(i.avaluo_total, 0) dif_av_total       
  from (select max(s1.id) id from simulacion s1 where s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where s2.origen = 'I') si
  join sim_predio a
        on a.id_simulacion = sa.id
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join sim_predio i
        on i.id_simulacion = si.id
       and i.rol = a.rol
       and coalesce(i.avaluo_total, 0) != coalesce(a.avaluo_total, 0)       
  left join comuna c
        on c.cod_comuna = a.cod_comuna
  left join sim_participacion_bien_comun pbc
        on pbc.id_simulacion = a.id_simulacion
       and pbc.rol_predio = a.rol
       and a.tiene_bien_comun = 1
  left join sim_predio abc
        on abc.id_simulacion = a.id_simulacion
       and abc.rol = pbc.rol_bien_comun
       and abc.tipo = 'BC'
  left join sim_predio ibc
        on ibc.id_simulacion = i.id_simulacion
       and ibc.rol = abc.rol
  left join diferencia d 
        on d.rol = a.rol 
       and d.dif_terreno + d.dif_construccion > 0
 where d.rol is null
 order by abs(coalesce(i.avaluo_total, 0) - coalesce(a.avaluo_total, 0)) desc
 limit 200;

create view v_dif_exencion_200 as
select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.cod_destino,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       coalesce(a.avaluo_total, 0) - coalesce(i.avaluo_total, 0) dif_av_total,
       s.avaluo_exento_hab,
       coalesce(a.cod_exencion1, '') cod_exencion1,
       coalesce(a.ano_exencion1, '') ano_exencion1,
       coalesce(a.factor_exencion1, '') factor_exencion1,
       coalesce(a.cod_exencion2, '') cod_exencion2,
       coalesce(a.ano_exencion2, '') ano_exencion2,
       coalesce(a.factor_exencion2, '') factor_exencion2,
       coalesce(a.cod_exencion_particular, '') cod_exencion_particular,
       coalesce(a.factor_exencion_particular, '') factor_exencion_particular,
       coalesce(a.cod_exencion, '') cod_exencion,
       a.factor_exencion factor_exencion_a,
       i.factor_exencion factor_exencion_i,
       1 - coalesce(t.tasa, 1) tasa_exencion_comuna,
       a.avaluo_exento_comuna,
       a.avaluo_exento_partes,
       a.avaluo_exento_factor,
       a.avaluo_exento_habitacional,
       0 avaluo_exento_calculado,
       a.avaluo_exento av_exento_a,
       i.avaluo_exento av_exento_i,
       coalesce(a.avaluo_exento, 0) - coalesce(i.avaluo_exento, 0) dif_av_exento
  from (select max(s1.id) id from simulacion s1 where s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where s2.origen = 'I') si
  join simulacion s
        on s.id = sa.id
  join sim_predio a
        on a.id_simulacion = sa.id
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join sim_predio i
        on i.id_simulacion = si.id
       and i.rol = a.rol
       and coalesce(i.avaluo_exento, 0) != coalesce(a.avaluo_exento, 0)
  left join comuna c
        on c.cod_comuna = a.cod_comuna
  left join tasa_comuna t
        on t.id_simulacion = sa.id
       and t.cod_comuna = a.cod_comuna
  left join diferencia d 
        on d.rol = a.rol 
       and d.dif_terreno + d.dif_construccion + d.dif_predio > 0
 where d.rol is null
 order by abs(coalesce(i.avaluo_exento, 0) - coalesce(a.avaluo_exento, 0)) desc
 limit 200;

create view v_dif_exencion_iquique_200 as
select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.cod_destino,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       coalesce(a.avaluo_total, 0) - coalesce(i.avaluo_total, 0) dif_av_total,
       s.avaluo_exento_hab,
       coalesce(a.cod_exencion1, '') cod_exencion1,
       coalesce(a.ano_exencion1, '') ano_exencion1,
       coalesce(a.factor_exencion1, '') factor_exencion1,
       coalesce(a.cod_exencion2, '') cod_exencion2,
       coalesce(a.ano_exencion2, '') ano_exencion2,
       coalesce(a.factor_exencion2, '') factor_exencion2,
       coalesce(a.cod_exencion_particular, '') cod_exencion_particular,
       coalesce(a.factor_exencion_particular, '') factor_exencion_particular,
       coalesce(a.cod_exencion, '') cod_exencion,
       a.factor_exencion factor_exencion_a,
       i.factor_exencion factor_exencion_i,
       1 - coalesce(t.tasa, 1) tasa_exencion_comuna,
       a.avaluo_exento_comuna,
       a.avaluo_exento_partes,
       a.avaluo_exento_factor,
       a.avaluo_exento_habitacional,
       0 avaluo_exento_calculado,
       a.avaluo_exento av_exento_a,
       i.avaluo_exento av_exento_i,
       coalesce(a.avaluo_exento, 0) - coalesce(i.avaluo_exento, 0) dif_av_exento
  from (select max(s1.id) id from simulacion s1 where s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where s2.origen = 'I') si
  join simulacion s
        on s.id = sa.id
  join sim_predio a
        on a.id_simulacion = sa.id
       and a.cod_comuna = '01201'
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join sim_predio i
        on i.id_simulacion = si.id
       and i.rol = a.rol
       and coalesce(i.avaluo_exento, 0) != coalesce(a.avaluo_exento, 0)
  left join comuna c
        on c.cod_comuna = a.cod_comuna
  left join tasa_comuna t
        on t.id_simulacion = sa.id
       and t.cod_comuna = a.cod_comuna
  left join diferencia d on d.rol = a.rol 
 where d.rol is null
 order by abs(coalesce(i.avaluo_exento, 0) - coalesce(a.avaluo_exento, 0)) desc
 limit 200;

create view v_dif_contribuciones_200 as
select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.eac_base,
       a.cod_destino,
       a.cod_ubicacion,
       a.inicio_sobretasa,
       a.fin_sobretasa,
       a.anulacion_sobretasa,
       a.tipo_abandono,
       
       pe.avaluo_total_anterior,
       round(pe.avaluo_total_anterior * e.factor_actualizacion) as avaluo_total_anterior_ajustado,
       pe.avaluo_exento_anterior,
       round(pe.avaluo_exento_anterior * e.factor_actualizacion) as avaluo_exento_anterior_ajustado,
       a.avaluo_exento_anterior_externo,

       a.avaluo_total,
       a.avaluo_exento,
       coalesce(a.hay_sobretasa, '') hay_sobretasa,

       a.tasa_menor_anterior,
       a.tasa_mayor_anterior,
       s.avaluo_cambio_tasa_anterior,
       e.factor_actualizacion,

       a.tasa_menor,
       a.tasa_mayor,
       s.avaluo_cambio_tasa,
       round(round(s.cuota_base_minima) * s.ipc_desde_creacion),
       
       a.cuota_comparacion,
       a.cuota_sin_benef_alza_gradual,
       a.cuota_base,
       ca.cont_adicional adicional,
       ca.cont_sobretasa sobretasa,
       ca.cont_neta_1 neta1,
       ca.cont_neta_2 neta2,
       
       ca.cuota1 as cuota1_a,
       ca.cuota2 as cuota2_a,
       
       ci.cuota1 as cuota1_i,
       ca.cuota1 - ci.cuota1 as dif_cuota1,
       ci.cuota2 as cuota2_i,
       ca.cuota2 - ci.cuota2 as dif_cuota2,
       ci.cnt_pre_cuota_compara,
       ci.cont_sin_benef_alza_gradual,
       ci.cont_adicional,
       ci.cont_sobretasa,
       ci.cont_neta_1,
       ci.cont_neta_2
  from (select max(s1.id) id from simulacion s1 where binary s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where binary s2.origen = 'I') si
  join simulacion s
        on s.id = sa.id
  join sim_predio a
        on a.id_simulacion = sa.id
       -- and a.cod_comuna = '01201' -- Iquique, por ahora
       -- and a.cod_comuna = '04101' -- La Serena, por ahora
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join predio_eac pe
        on pe.eac = '14'
       and pe.rol = a.rol
  join sim_predio i
        on i.id_simulacion = si.id
       and i.rol = a.rol
  join eac_base e
        on e.eac = s.eac
       and e.eac_base = a.eac_base 
  join sim_contribuciones2 ca
        on ca.id_simulacion = sa.id
       and ca.rol = a.rol 
  join sim_contribuciones2 ci
        on ci.id_simulacion = si.id
       and ci.rol = a.rol 
  left join comuna c
        on c.cod_comuna = a.cod_comuna_actual
  left join tasa_comuna t
        on t.id_simulacion = sa.id
       and t.cod_comuna = a.cod_comuna
  left join diferencia d 
        on d.rol = a.rol 
       and d.dif_terreno + d.dif_construccion + d.dif_predio + d.dif_exencion > 0
 where d.rol is null
   and coalesce(ca.cuota1, 0) <> coalesce(ci.cuota1, 0)
 order by abs(coalesce(ca.cuota1, 0) - coalesce(ci.cuota1, 0)) desc,
          coalesce(ca.cuota1, 0) - coalesce(ci.cuota1, 0) desc,
          abs(coalesce(ca.cuota2, 0) - coalesce(ci.cuota2, 0)) desc,
          coalesce(ca.cuota2, 0) - coalesce(ci.cuota2, 0) desc,
          a.rol
 limit 200;

create view v_dif_contribuciones_ord2_200 as
select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.eac_base,
       a.cod_destino,
       a.cod_ubicacion,
       a.inicio_sobretasa,
       a.fin_sobretasa,
       a.anulacion_sobretasa,
       a.tipo_abandono,
       
       pe.avaluo_total_anterior,
       round(pe.avaluo_total_anterior * e.factor_actualizacion) as avaluo_total_anterior_ajustado,
       pe.avaluo_exento_anterior,
       round(pe.avaluo_exento_anterior * e.factor_actualizacion) as avaluo_exento_anterior_ajustado,
       a.avaluo_exento_anterior_externo,

       a.avaluo_total,
       a.avaluo_exento,
       coalesce(a.hay_sobretasa, '') hay_sobretasa,

       a.tasa_menor_anterior,
       a.tasa_mayor_anterior,
       s.avaluo_cambio_tasa_anterior,
       e.factor_actualizacion,

       a.tasa_menor,
       a.tasa_mayor,
       s.avaluo_cambio_tasa,
       round(round(s.cuota_base_minima) * s.ipc_desde_creacion),
       
       a.cuota_comparacion,
       a.cuota_sin_benef_alza_gradual,
       a.cuota_base,
       ca.cont_adicional adicional,
       ca.cont_sobretasa sobretasa,
       ca.cont_neta_1 neta1,
       ca.cont_neta_2 neta2,
       
       ca.cuota1 as cuota1_a,
       ca.cuota2 as cuota2_a,
       
       ci.cuota1 as cuota1_i,
       ca.cuota1 - ci.cuota1 as dif_cuota1,
       ci.cuota2 as cuota2_i,
       ca.cuota2 - ci.cuota2 as dif_cuota2,
       ci.cnt_pre_cuota_compara,
       ci.cont_sin_benef_alza_gradual,
       ci.cont_adicional,
       ci.cont_sobretasa,
       ci.cont_neta_1,
       ci.cont_neta_2
  from (select max(s1.id) id from simulacion s1 where binary s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where binary s2.origen = 'I') si
  join simulacion s
        on s.id = sa.id
  join sim_predio a
        on a.id_simulacion = sa.id
       -- and a.cod_comuna = '01201' -- Iquique, por ahora
       -- and a.cod_comuna = '04101' -- La Serena, por ahora
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join predio_eac pe
        on pe.eac = '14'
       and pe.rol = a.rol
  join sim_predio i
        on i.id_simulacion = si.id
       and i.rol = a.rol
  join eac_base e
        on e.eac = s.eac
       and e.eac_base = a.eac_base 
  join sim_contribuciones2 ca
        on ca.id_simulacion = sa.id
       and ca.rol = a.rol 
  join sim_contribuciones2 ci
        on ci.id_simulacion = si.id
       and ci.rol = a.rol 
  left join comuna c
        on c.cod_comuna = a.cod_comuna_actual
  left join tasa_comuna t
        on t.id_simulacion = sa.id
       and t.cod_comuna = a.cod_comuna
  left join diferencia d 
        on d.rol = a.rol 
       and d.dif_terreno + d.dif_construccion + d.dif_predio + d.dif_exencion > 0
 where d.rol is null
   and coalesce(ca.cuota2, 0) <> coalesce(ci.cuota2, 0)
 order by abs(coalesce(ca.cuota2, 0) - coalesce(ci.cuota2, 0)) desc,
          coalesce(ca.cuota2, 0) - coalesce(ci.cuota2, 0) desc,
          abs(coalesce(ca.cuota1, 0) - coalesce(ci.cuota1, 0)) desc,
          coalesce(ca.cuota1, 0) - coalesce(ci.cuota1, 0) desc,
          a.rol
 limit 200;

create view v_equ_contribuciones_200 as
select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.cod_destino,
       
       pe.avaluo_total_anterior,
       round(pe.avaluo_total_anterior * e.factor_actualizacion) as avaluo_total_anterior_ajustado,
       pe.avaluo_exento_anterior,
       round(pe.avaluo_exento_anterior * e.factor_actualizacion) as avaluo_exento_anterior_ajustado,

       a.avaluo_total,
       a.avaluo_exento,
       a.hay_sobretasa,

       a.tasa_menor_anterior,
       a.tasa_mayor_anterior,
       s.avaluo_cambio_tasa_anterior,
       e.factor_actualizacion,

       a.tasa_menor,
       a.tasa_mayor,
       s.avaluo_cambio_tasa,
       round(s.cuota_base_minima),
       
       0 as cuota_comparacion,
       0 as cuota_sin_benef_gradual,
       0 as cuota_base,
       0 as adicional,
       0 as sobretasa,
       0 as neta_1,
       0 as cuota_calc_1,
       0 as neta_2,
       0 as cuota_calc_2,
       
       ca.cuota1 as cuota1_a,
       ca.cuota2 as cuota2_a,
       
       ci.cuota1 as cuota1_i,
       ca.cuota1 - ci.cuota1 as dif_cuota1,
       ci.cuota2 as cuota2_i,
       ca.cuota2 - ci.cuota2 as dif_cuota2,
       ci.cnt_pre_cuota_compara,
       0 as dif_cuota_comparacion,
       ci.cont_sin_benef_alza_gradual,
       0 as dif_sin_benef_alza_gradual,
       ci.cont_adicional,
       0 as dif_adicional,
       ci.cont_sobretasa,
       0 as dif_sobretasa,
       ci.cont_neta_1,
       0 as dif_neta1,
       ci.cont_neta_2,
       0 as dif_neta2
  from (select max(s1.id) id from simulacion s1 where s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where s2.origen = 'I') si
  join simulacion s
        on s.id = sa.id
  join sim_predio a
        on a.id_simulacion = sa.id
       -- and a.cod_comuna = '01201' -- Iquique, por ahora
       and a.cod_comuna = '04101' -- La Serena, por ahora
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join predio_eac pe
        on pe.eac = '14'
       and pe.rol = a.rol
  join sim_predio i
        on i.id_simulacion = si.id
       and i.rol = a.rol
  join eac_base e
        on e.eac = s.eac
       and e.eac_base = a.eac_base 
  join sim_contribuciones2 ca
        on ca.id_simulacion = sa.id
       and ca.rol = a.rol 
  join sim_contribuciones2 ci
        on ci.id_simulacion = si.id
       and ci.rol = a.rol 
  left join comuna c
        on c.cod_comuna = a.cod_comuna
  left join tasa_comuna t
        on t.id_simulacion = sa.id
       and t.cod_comuna = a.cod_comuna
  left join diferencia d 
        on d.rol = a.rol 
       and d.dif_terreno + d.dif_construccion + d.dif_predio + d.dif_exencion > 0
 where d.rol is null
 order by abs(coalesce(ca.cuota1, 0) - coalesce(ci.cuota1, 0)),
          coalesce(ca.cuota1, 0) - coalesce(ci.cuota1, 0),
          abs(coalesce(ca.cuota2, 0) - coalesce(ci.cuota2, 0)),
          coalesce(ca.cuota2, 0) - coalesce(ci.cuota2, 0),
          a.rol
 limit 200;

create view v_dif_contribuciones_200_ct as -- ct: cambio tasas
select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.eac_base,
       a.cod_destino,
       a.cod_ubicacion,
       a.inicio_sobretasa,
       a.fin_sobretasa,
       a.anulacion_sobretasa,
       a.tipo_abandono,
       
       -- pe.avaluo_total_anterior,
       round(pe.avaluo_total_anterior * e.factor_actualizacion) as avaluo_total_anterior_ajustado,
       -- pe.avaluo_exento_anterior,
       -- round(pe.avaluo_exento_anterior * e.factor_actualizacion) as avaluo_exento_anterior_ajustado,
       a.avaluo_exento_anterior_externo,

       a.avaluo_total,
       a.avaluo_exento,
       coalesce(a.hay_sobretasa, '') hay_sobretasa,

       a.tasa_menor_anterior,
       a.tasa_mayor_anterior,
       s.avaluo_cambio_tasa_anterior,
       e.factor_actualizacion,

       a.tasa_menor,
       a.tasa_mayor,
       s.avaluo_cambio_tasa,
       round(round(s.cuota_base_minima) * s.ipc_desde_creacion),
       
       ca.cnt_pre_cuota_compara c_comparacion_a,
       ca.cont_sin_benef_alza_gradual c_sin_benef_alza_gradual_a,
       ca.cnt_pre_cbase c_base_a,
       ca.cont_adicional adicional_a,
       ca.cont_sobretasa sobretasa_a,
       ca.cont_neta_1_final neta1_a,
       ca.cont_neta_2 neta2_a,
       
       ca.cuota1 as cuota1_a,
       ca.cuota2 as cuota2_a,
       
       ci.cnt_pre_cuota_compara c_comparacion_i,
       ci.cont_sin_benef_alza_gradual c_sin_benef_alza_gradual_i,
       ci.cnt_pre_cbase c_base_i,
       ci.cont_adicional adicional_i,
       ci.cont_sobretasa sobretasa_i,
       ci.cont_neta_1_final neta1_i,
       ca.cont_neta_1_final - ci.cont_neta_1_final as dif_cuota_neta1,
       ci.cont_neta_2 neta2_i,
       ca.cont_neta_2 - ci.cont_neta_2 as dif_cuota_neta2,
       ci.cuota1 as cuota1_i,
       ca.cuota1 - ci.cuota1 as dif_cuota1,
       ci.cuota2 as cuota2_i,
       ca.cuota2 - ci.cuota2 as dif_cuota2
  from (select max(s1.id) id from simulacion s1 where binary s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where binary s2.origen = 'I') si
  join simulacion s
        on s.id = sa.id
  join sim_predio a
        on a.id_simulacion = si.id
       -- and a.cod_comuna = '01201' -- Iquique, por ahora
       -- and a.cod_comuna = '04101' -- La Serena, por ahora
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join predio_eac pe
        on pe.eac = '14'
       and pe.rol = a.rol
  join eac_base e
        on e.eac = s.eac
       and e.eac_base = a.eac_base 
  join sim_contribuciones2 ca
        on ca.id_simulacion = sa.id
       and ca.rol = a.rol 
  join sim_contribuciones2 ci
        on ci.id_simulacion = si.id
       and ci.rol = a.rol 
  left join comuna c
        on c.cod_comuna = a.cod_comuna_actual
  left join tasa_comuna t
        on t.id_simulacion = sa.id
       and t.cod_comuna = a.cod_comuna
 -- where coalesce(ca.cuota1, 0) <> coalesce(ci.cuota1, 0)
 where coalesce(ca.cont_neta_1_final, 0) <> coalesce(ci.cont_neta_1_final, 0)
 order by abs(coalesce(ca.cont_neta_1_final, 0) - coalesce(ci.cont_neta_1_final, 0)) desc,
          a.rol
 limit 200;

create view v_contrib_qa as
select c.id_simulacion,
       count(*) cnt,
       sum(c.es_afecto) cnt_afectos,
       sum(c.cnt_reav_avl_exento) avaluo_exento,
       sum(c.cont_sin_benef_alza_gradual) cont_sin_bag,
       sum(c.cont_adicional) cont_adicional,
       sum(c.cont_neta_1_final) cont_neta_1,
       sum(c.cuota1) cuota1
  from sim_contribuciones2 c
 where c.id_simulacion in (101, 107, 110, 112, 113)
   and c.num_predio < '70000'
   and c.ano_vigencia_desde < 2022
 group by c.id_simulacion;

create view v_nuevos_roles_afectos as
select count(*),
       sum(s.cuota1) sum_cuota1,
       max(s.cuota1) max_cuota1,
       avg(s.cuota1) avg_cuota1
  from sim_contribuciones2 r
  join sim_contribuciones2 s
        on s.id_simulacion = 113
       and s.rol = r.rol 
 where r.id_simulacion = 110
   and r.cuota1 = 0
   and s.cuota1 > 0;

create view v_roles_cambian_avaluo as
select count(*),
       min(r.avaluo_total) min_avaluo,
       sum(r.cuota1) sum_cuota1,
       max(r.cuota1) max_cuota1,
       avg(r.cuota1) avg_cuota1,
       sum(s.cuota1) sum_cuota1_sim,
       max(s.cuota1) max_cuota1_sim,
       avg(s.cuota1) avg_cuota1_sim
  from sim_contribuciones2 r
  join sim_contribuciones2 s
        on s.id_simulacion = 113
       and s.rol = r.rol 
 where r.id_simulacion = 110
   and r.cuota1 > 0
   and s.cuota1 > r.cuota1;

create view v_roles_cambian_avaluo as
select count(*),
       min(r.cnt_reav_avl_total) min_avaluo,
       sum(r.cuota1) sum_cuota1,
       max(r.cuota1) max_cuota1,
       avg(r.cuota1) avg_cuota1,
       sum(s.cuota1) sum_cuota1_sim,
       max(s.cuota1) max_cuota1_sim,
       avg(s.cuota1) avg_cuota1_sim
  from sim_contribuciones2 r
  join sim_contribuciones2 s
        on s.id_simulacion = 113
       and s.rol = r.rol 
 where r.id_simulacion = 110
   and r.cuota1 > 0
   and s.cuota1 > r.cuota1;

create view v_detalle_roles_cambian_avaluo as
select r.rol,
       r.cnt_reav_avl_total,
       r.cuota1,
       s.cuota1,
       round((s.cuota1 / r.cuota1 - 1) * 100, 2) as cambio
  from sim_contribuciones2 r
  join sim_contribuciones2 s
        on s.id_simulacion = 113
       and s.rol = r.rol 
 where r.id_simulacion = 110
   and r.cnt_reav_avl_total < 500000000
   and r.cuota1 > 0
   and s.cuota1 > 23000
   and s.cuota1 - r.cuota1 > 1000
 order by r.cnt_reav_avl_total desc
 limit 20;

