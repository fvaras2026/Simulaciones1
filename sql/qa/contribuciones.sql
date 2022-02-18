select *
  from v_dif_contribuciones_200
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
