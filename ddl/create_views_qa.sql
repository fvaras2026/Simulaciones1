use avaluo;

/* drop views */

drop view if exists v_linea_cia cascade;
drop view if exists v_linea_tia cascade;

/* create views */

-- dejar solo factores de lineas terreno
create view v_linea_tia as
select li.rol,
       li.num_linea,
       li.cod_ah ah_i,
       la.cod_ah ah_a,
       li.factor_altura f_altura_i,
       la.factor_altura f_altura_a,
       li.factor_comuna_ah f_comuna_ah_i,
       la.factor_comuna_ah f_comuna_ah_a,
       li.factor_comunal f_comunal_i,
       la.factor_comunal f_comunal_a,
       li.factor_condicion f_condicion_i,
       la.factor_condicion f_condicion_a,
       li.factor_corrector_comercial f_corrector_comercial_i,
       la.factor_corrector_comercial f_corrector_comercial_a,
       li.factor_depreciacion f_depreciacion_i,
       la.factor_depreciacion f_depreciacion_a,
       li.factor_excepcion f_excepcion_i,
       la.factor_excepcion f_excepcion_a,
       li.factor_frente_fondo f_frente_fondo_i,
       la.factor_frente_fondo f_frente_fondo_a,
       li.factor_guia_comercial f_guia_comercial_i,
       la.factor_guia_comercial f_guia_comercial_a,
       li.factor_guia_terreno f_guia_terreno_i,
       la.factor_guia_terreno f_guia_terreno_a,
       li.factor_otros f_otros_i,
       la.factor_otros f_otros_a,
       li.factor_superficie f_superficie_i,
       la.factor_superficie f_superficie_a,
       li.avaluo avaluo_i,
       la.avaluo avaluo_a
  from sim_linea li
  join sim_linea la
        on la.id_simulacion = 10
       and la.rol = li.rol
       and la.tipo in ('TA','TN')
       and la.num_linea = li.num_linea 
 where li.id_simulacion = 7
   and li.tipo in ('TA','TN');
