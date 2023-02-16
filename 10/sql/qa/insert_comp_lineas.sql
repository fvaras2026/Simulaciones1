insert into sim_linea_comp(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       num_linea,
       cod_comuna,
       cod_ah,
       factores_iguales,
       avaluo_1,
       avaluo_2)
select id_simulacion_i,
       id_simulacion_a,
       rol,
       rol_actual,
       tipo,
       num_linea,
       cod_comuna,
       ah_a,
       case -- factores de construccion
            -- when coalesce(f_comunal_i,             -1) != coalesce(f_comunal_a,             -1) then 0
            -- when coalesce(f_condicion_i,           -1) != coalesce(f_condicion_a,           -1) then 0
            when coalesce(cod_condicion_i,        '-') != coalesce(cod_condicion_a,        '-') then 0
            when coalesce(f_corrector_comercial_i, -1) != coalesce(f_corrector_comercial_i, -1) then 0
            when coalesce(f_depreciacion_i,        -1) != coalesce(f_depreciacion_a,        -1) then 0
            when coalesce(f_guia_comercial_i,      -1) != coalesce(f_guia_comercial_a,      -1) then 0
            when coalesce(f_otros_i,               -1) != coalesce(f_otros_a,               -1) then 0
            else 1
       end,
       avaluo_i,
       avaluo_a
  from v_linea_cia
 where id_simulacion_i = 17
   and id_simulacion_a = 30;

insert into sim_linea_comp(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       num_linea,
       cod_comuna,
       cod_ah,
       factores_iguales,
       avaluo_1,
       avaluo_2)
select id_simulacion_i,
       id_simulacion_a,
       rol,
       rol_actual,
       tipo,
       num_linea,
       cod_comuna,
       ah_a,
       case -- factores de terreno
            when coalesce(ah_i,             -1) != coalesce(ah_a,             -1) then 0
            when coalesce(f_altura_i,       -1) != coalesce(f_altura_a,       -1) then 0
            when coalesce(f_excepcion_i,    -1) != coalesce(f_excepcion_a,    -1) then 0
            when coalesce(f_frente_fondo_i, -1) != coalesce(f_frente_fondo_a, -1) then 0
            when coalesce(f_guia_terreno_i, -1) != coalesce(f_guia_terreno_a, -1) then 0
            when coalesce(f_superficie_i,   -1) != coalesce(f_superficie_a,   -1) then 0
            else 1
       end,
       avaluo_i,
       avaluo_a
  from v_linea_tia
 where id_simulacion_i = 17
   and id_simulacion_a = 30;
