use avaluo;

/* drop views */

drop view if exists v_linea_cia cascade;
drop view if exists v_linea_tia cascade;
drop view if exists v_resumen_construccion cascade;
drop view if exists v_resumen_terreno cascade;

/* create views */

create view v_linea_cia as
select li.rol,
       li.num_linea,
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
       coalesce(li.avaluo, 0) avaluo_i,
       coalesce(la.avaluo, 0) avaluo_a
  from sim_linea li
  join sim_linea la
        on la.id_simulacion = 10
       and la.rol = li.rol
       and la.tipo in ('TA','TN')
       and la.num_linea = li.num_linea 
 where li.id_simulacion = 7
   and li.tipo = 'CO';

create view v_linea_tia as
select li.rol,
       li.num_linea,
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
        on la.id_simulacion = 10
       and la.rol = li.rol
       and la.tipo in ('TA','TN')
       and la.num_linea = li.num_linea 
 where li.id_simulacion = 7
   and li.tipo in ('TA','TN');

create view v_resumen_construccion as
select sum(case when f_depreciacion_i =  f_depreciacion_a then 1 else 0 end) f_depreciacion_ok,
       sum(case when f_depreciacion_i != f_depreciacion_a then 1 else 0 end) f_depreciacion_dif,
       sum(case when f_guia_comercial_i =  f_guia_comercial_a then 1 else 0 end) f_guia_comercial_ok,
       sum(case when f_guia_comercial_i != f_guia_comercial_a then 1 else 0 end) f_guia_comercial_dif,
       sum(case when f_corrector_comercial_i =  f_corrector_comercial_a then 1 else 0 end) f_corrector_comercial_ok,
       sum(case when f_corrector_comercial_i != f_corrector_comercial_a then 1 else 0 end) f_corrector_comercial_dif,
       sum(case when f_comunal_i =  f_comunal_a then 1 else 0 end) f_comunal_ok,
       sum(case when f_comunal_i != f_comunal_a then 1 else 0 end) f_comunal_dif,
       sum(case when f_otros_i =  f_otros_a then 1 else 0 end) f_otros_ok,
       sum(case when f_otros_i != f_otros_a then 1 else 0 end) f_otros_dif,
       sum(case when f_condicion_i =  f_condicion_a then 1 else 0 end) f_condicion_ok,
       sum(case when f_condicion_i != f_condicion_a then 1 else 0 end) f_condicion_dif,
       sum(case when avaluo_i =  avaluo_a then 1 else 0 end) avaluo_ok,
       sum(case when avaluo_i != avaluo_a then 1 else 0 end) avaluo_dif
  from v_linea_cia;

create view v_resumen_terreno as
select sum(case when ah_i =  ah_a then 1 else 0 end) ah_ok,
       sum(case when ah_i != ah_a then 1 else 0 end) ah_dif,
       sum(case when f_altura_i =  f_altura_a then 1 else 0 end) f_altura_ok,
       sum(case when f_altura_i != f_altura_a then 1 else 0 end) f_altura_dif,
       sum(case when f_comuna_ah_i =  f_comuna_ah_a then 1 else 0 end) f_comuna_ah_ok,
       sum(case when f_comuna_ah_i != f_comuna_ah_a then 1 else 0 end) f_comuna_ah_dif,
       sum(case when f_excepcion_i =  f_excepcion_a then 1 else 0 end) f_excepcion_ok,
       sum(case when f_excepcion_i != f_excepcion_a then 1 else 0 end) f_excepcion_dif,
       sum(case when f_frente_fondo_i =  f_frente_fondo_a then 1 else 0 end) f_frente_fondo_ok,
       sum(case when f_frente_fondo_i != f_frente_fondo_a then 1 else 0 end) f_frente_fondo_dif,
       sum(case when f_guia_terreno_i =  f_guia_terreno_a then 1 else 0 end) f_guia_terreno_ok,
       sum(case when f_guia_terreno_i != f_guia_terreno_a then 1 else 0 end) f_guia_terreno_dif,
       sum(case when f_superficie_i =  f_superficie_a then 1 else 0 end) f_superficie_ok,
       sum(case when f_superficie_i != f_superficie_a then 1 else 0 end) f_superficie_dif,
       sum(case when avaluo_i =  avaluo_a then 1 else 0 end) avaluo_ok,
       sum(case when avaluo_i != avaluo_a then 1 else 0 end) avaluo_dif
  from v_linea_tia;
