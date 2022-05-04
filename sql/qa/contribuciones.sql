select *
  from v_dif_contribuciones_200
  into outfile 'export/resumen/dif_contribuciones_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_dif_contribuciones_200_ct
  into outfile 'export/resumen/dif_contribuciones_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_dif_contribuciones_ord2_200
  into outfile 'export/resumen/dif_contribuciones_ord2_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_equ_contribuciones_200
  into outfile 'export/resumen/equ_contribuciones_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select p.rol,
       p.tipo,
       p.cod_destino,
       p.avaluo_vigente_1,
       p.avaluo_1,
       p.avaluo_exento_vigente_1,
       p.avaluo_exento_1,
       -- p.tasa_menor_vigente,
       p.tasa_menor / 100.0,
       -- p.tasa_mayor_vigente,
       p.tasa_mayor / 100.0,
       p.avaluo_cambio_tasa_vigente,
       p.avaluo_cambio_tasa,
       p.factor_actualizacion,
       -- 0 as av_vigente_actualizado,
       0 as parte_habitacional_1,
       0 as parte_habitacional_2,
       0 as no_habitacional,
       0 as cuota_anual,
       0 as cuota_comparacion_calc,
       p.cuota_comparacion_1,
       p.cuota_comparacion_2,
       0 as cuota_base_calc,
       p.cuota_base_1,
       p.cuota_base_2,
       0 as cuota_sin_alza_gradual_hab1,
       0 as cuota_sin_alza_gradual_hab2,
       0 as cuota_sin_alza_gradual_no_hab,
       0 as cuota_sin_alza_gradual_anual,
       0 as cuota_sin_alza_gradual_semestral,
       p.cuota_sin_benef_alza_gradual_1,
       p.cuota_sin_benef_alza_gradual_2,
       0 as cuota_neta_calc,
       p.cuota_neta_1,
       p.cuota_neta_2,
       0 as cont_adicional_hab,
       0 as cont_adicional_no_hab,
       0 as cont_adicional_calc,
       p.cont_adicional_1,
       p.cont_adicional_2,
       p.aplica_sobretasa,
       0 as cont_sobretasa_calc,
       p.cont_sobretasa_1,
       p.cont_sobretasa_2,
       0 as cuota1_calc,
       p.cuota1_1,
       p.cuota1_2,
       abs(p.cuota1_1 - p.cuota1_2) dif
  from sim_predio_comp p
 where p.avaluo_1 = p.avaluo_2
   and p.avaluo_exento_1 = p.avaluo_exento_2
   and p.cuota1_1 != p.cuota1_2
 order by abs(p.cuota1_1 - p.cuota1_2) desc,
       p.rol
 limit 20;

select c.id_simulacion,
       sum(case p.cod_destino when 'H' then c.cont_neta_1_final else 0 end) neta1_habitacional,
       sum(c.cont_neta_1_final) neta1_total
  from sim_contribuciones2 c
  join sim_predio p
        on p.id_simulacion = 53
       and p.rol = c.rol
       and p.ano_vigencia_desde < 2022 -- eac.ano
       and p.tipo not in ('PA', 'BC')
 where c.id_simulacion between 103 and 104
 group by c.id_simulacion;

select c.id_simulacion,
       count(*),
       sum(case p.cod_destino when 'H' then c.cont_neta_1_final else 0 end) neta1_habitacional,
       sum(c.cont_neta_1_final) neta1_total
  from sim_contribuciones2 c
  join sim_predio p
        on p.id_simulacion = 94
       and p.rol = c.rol
       and p.ano_vigencia_desde < 2022 -- eac.ano
       and p.tipo not in ('PA', 'BC')
 where c.id_simulacion between 94 and 100
 group by c.id_simulacion;

select c.id_simulacion,
       cm.nombre_comuna comuna,
       sum(c.cnt_pre_cuota_compara) cuota_comparacion, 
       sum(c.cont_sin_benef_alza_gradual) sin_beneficio_gradual,
       sum(c.cont_neta_1_calc) neta1_calc,
       sum(c.cont_neta_1) neta1,
       sum(c.cont_neta_1_final) neta1_final
  from sim_contribuciones2 c
  join sim_predio p
        on p.id_simulacion = 53
       and p.rol = c.rol
       and p.ano_vigencia_desde < 2022 -- eac.ano
       and p.tipo not in ('PA', 'BC')
       and p.cod_destino = 'H'
  join comuna cm
        on cm.cod_comuna = p.cod_comuna_actual
 -- where c.id_simulacion in (53, 79)
 where c.id_simulacion >= 53
 group by c.id_simulacion
 order by 1, 2;
 

select ca.rol,
       ca.cont_neta_1,
       ci.cont_neta_1,
       ca.cont_neta_1 - ci.cont_neta_1 dif
  from sim_contribuciones2 ci
  join sim_predio p
        on p.id_simulacion = 53
       and p.rol = ci.rol
       and p.ano_vigencia_desde < 2022 -- eac.ano
       and p.tipo not in ('PA', 'BC')
       and p.cod_destino = 'H'
  join sim_contribuciones2 ca
        on ca.id_simulacion = 79
       and ca.rol = ci.rol
 where ci.id_simulacion = 53
 order by abs(ca.cont_neta_1 - ci.cont_neta_1) desc
 limit 20;

select count(*)
  from sim_predio sp 
 where sp.id_simulacion = 101
   and sp.cod_comuna = '01101'
   and sp.ano_vigencia_desde < 2022
   and sp.num_predio_actual < '70000'
   and coalesce(sp.avaluo_total, 0) > coalesce(sp.avaluo_exento, 0);
   
select count(*)
  from sim_predio sp
  join predio_eac pe on pe.eac = '14' and pe.rol = sp.rol 
  join eac_base e on e.eac_base = pe.eac_base
 where sp.id_simulacion = 101
   and sp.cod_comuna = '01101'
   and sp.ano_vigencia_desde < 2022
   and sp.num_predio_actual < '70000'
   and coalesce(e.factor_actualizacion * pe.avaluo_total_anterior, 0) > coalesce(sp.avaluo_exento_anterior_externo, 0);
   
select count(*) 
  from predio p
  join predio_eac pe
        on pe.eac = '14' 
       and pe.rol = p.rol 
       and pe.ano_vigencia_desde < 2022
 where p.cod_comuna = '01101' 
   and p.num_predio < '70000';

select count(*) 
  from sim_predio p
 where p.id_simulacion = 101
   and p.cod_comuna = '01101' 
   and p.num_predio < '70000'
   and p.ano_vigencia_desde < 2022
   and p.avaluo_total > p.avaluo_exento;
   
select count(*)
  from stg_contribucion
 where p.cod_comuna = '01101' 
   and p.num_predio < '70000'
   and p.ano_vigencia_desde < 2022
   and p.avaluo_total > p.avaluo_exento;
 
select count(*) 
  from sim_predio p
  join sim_contribuciones2 c
        on c.id_simulacion = 101
       and c.rol = p.rol
       and c.cnt_pre_avl_total > c.cnt_pre_avl_exe_ajus
 where p.id_simulacion = 101
   and p.cod_comuna = '01101' 
   and p.num_predio < '70000'
   and p.ano_vigencia_desde < 2022;

select count(*) 
  from sim_predio p
  join sim_contribuciones2 c
        on c.id_simulacion = 101
       and c.rol = p.rol
       and c.cnt_reav_avl_total > c.cnt_reav_avl_exento
 where p.id_simulacion = 101
   and p.cod_comuna = '01101' 
   and p.num_predio < '70000'
   and p.ano_vigencia_desde < 2022;
  
select count(*) 
  from sim_predio p
  join stg_contribucion c
        on c.rol = p.rol
       and c.cnt_pre_avl_total > c.cnt_pre_avl_exento
 where p.id_simulacion = 101
   and p.cod_comuna = '01101' 
   and p.num_predio < '70000'
   and p.ano_vigencia_desde < 2022;

select count(*) 
  from sim_predio p
  join stg_contribucion c
        on c.rol = p.rol
 where p.id_simulacion = 101
   and p.cod_comuna_actual = '01211' 
   and p.num_predio < '70000'
   and p.ano_vigencia_desde < 2022;

select cont_neta_anterior,
               cont_neta_1_simulado,
               cont_neta_2_simulado,
               cuota_anterior,
               cuota1_simulado,
               cuota2_simulado
  from sal_contribucion co
 where co.tiempo = "simulado"
 limit 10;

select count(*) 
  from sim_predio p
 where p.id_simulacion = 101
   and p.num_predio < '70000'
   and p.ano_vigencia_desde < 2022;
   
-- 25/04:

-- 74.098 total
-- 15.881 afectos
select c.cod_ah,
       case when cod_destino = 'H' then 'habitacional' else 'no habitacional' end destino,
       count(*)
  from sim_contribuciones2 c
  join sim_predio p
        on p.id_simulacion = 101
       and p.rol = c.rol 
       and p.num_predio < '70000'
       and p.ano_vigencia_desde < 2022
  join comuna cm 
        on cm.cod_comuna = c.cod_comuna
  join direccion_regional dr
        on dr.cod_direccion_regional = cm.cod_direccion_regional
       and dr.nombre_direccion_regional = 'ARICA' 
 where c.id_simulacion = 101
   and c.cuota1 > 0
 group by c.cod_ah,
       case when cod_destino = 'H' then 'habitacional' else 'no habitacional' end
;

select cm.cod_comuna,
       cm.nombre_comuna,
       p.cod_ah,
       sum(c.cnt_pre_tot_pago) contribucion_anterior,
       sum(c.cuota1) contribucion_actual,
       0 as aumento,
       sum(case when l.factor_superficie <= 0.5 and p.cod_destino = 'H' then 1 else 0 end) h_bajo_05,
       sum(case when 0.5 < l.factor_superficie and l.factor_superficie < 1 and p.cod_destino = 'H' then 1 else 0 end) h_bajo_1,
       sum(case when coalesce(l.factor_superficie, 1) = 1 and p.cod_destino = 'H' then 1 else 0 end) h_1,
       sum(case when coalesce(p.factor_exencion, 0) = 0 and p.cod_destino = 'H' then 1 else 0 end) h_sin_exencion,
       sum(case when p.factor_exencion > 0 and p.cod_destino = 'H' then 1 else 0 end) h_con_exencion,
       sum(case when l.factor_superficie <= 0.5 and p.cod_destino <> 'H' then 1 else 0 end) nh_bajo_05,
       sum(case when 0.5 < l.factor_superficie and l.factor_superficie < 1 and p.cod_destino <> 'H' then 1 else 0 end) nh_bajo_1,
       sum(case when coalesce(l.factor_superficie, 1) = 1 and p.cod_destino <> 'H' then 1 else 0 end) nh_1,
       sum(case when coalesce(p.factor_exencion, 0) = 0 and p.cod_destino <> 'H' then 1 else 0 end) nh_sin_exencion,
       sum(case when p.factor_exencion > 0 and p.cod_destino <> 'H' then 1 else 0 end) nh_con_exencion
  from sim_contribuciones2 c
  join sim_predio p
        on p.id_simulacion = 101
       and p.rol = c.rol
       -- and p.cod_destino <> 'H'
  left join sim_linea l
        on l.id_simulacion = 101
       and l.rol = c.rol
       and l.tipo_terreno = 1
       -- and l.factor_superficie > 0.5
  join comuna cm
        on cm.cod_comuna = p.cod_comuna_actual
       -- and cm.nombre_comuna = 'ARICA' 
 where c.id_simulacion = 101
   -- and c.cod_comuna = '16403'
   -- and c.cuota1 >= 2500000
   -- and c.cuota1 >= 1400000
   -- and c.cnt_pre_tot_pago < 100000
   and (c.cuota1 - c.cnt_pre_tot_pago ) / c.cnt_pre_tot_pago > 1
 group by cm.cod_comuna,
       cm.nombre_comuna,
       p.cod_ah  
 order by 1, 2
  into outfile 'export/incremento_contribuciones_ah.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';

select cm.cod_comuna,
       cm.nombre_comuna,
       c.cnt_pre_tot_pago contribucion_anterior,
       c.cuota1 contribucion_actual,
       0 as aumento,
       p.cod_destino,
       p.cod_exencion,
       p.factor_exencion,
       max(l.factor_superficie) factor_superficie,
       max(l.factor_)
  from sim_contribuciones2 c
  join sim_predio p
        on p.id_simulacion = 101
       and p.rol = c.rol
  left join sim_linea l
        on l.id_simulacion = 101
       and l.rol = c.rol
       and l.tipo_terreno = 1
  join comuna cm
        on cm.cod_comuna = p.cod_comuna_actual
 where c.id_simulacion = 101
   and (c.cuota1 - c.cnt_pre_tot_pago) / c.cnt_pre_tot_pago > 1
 group by cm.cod_comuna,
       cm.nombre_comuna,
       c.cnt_pre_tot_pago,
       c.cuota1,
       p.cod_destino,
       p.cod_exencion,
       p.factor_exencion
 order by cm.cod_comuna,
       c.cuota1 / c.cnt_pre_tot_pago desc
  into outfile 'export/rol_incremento_contribuciones.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';


 order by 1 
  into outfile 'export/roles_incremento_contribuciones.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
