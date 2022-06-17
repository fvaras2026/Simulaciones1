-- contribuciones:

-- valores globales
select x10.cod_comuna,
       x10.cuota_comparacion,
       x20.cuota_comparacion,
       x10.cuota_neta1,
       x20.cuota_neta1,
       x10.cuota_neta1,
       x20.cuota1,
       x10.cuota2,
       x20.cuota_neta2,
       x10.cuota2,
       x20.cuota2
  from (
select 10 version,
       p.cod_comuna_actual cod_comuna,
       sum(c.cnt_pre_cuota_compara) cuota_comparacion,
       sum(c.cnt_reav_avl_total) avaluo_total,
       sum(c.cnt_reav_avl_exento) avaluo_exento,
       sum(c.cont_sin_benef_alza_gradual) sin_alza_gradual,
       sum(c.cont_adicional) adicional,
       sum(c.cont_sobretasa) sobretasa,
       sum(c.cont_neta_1_final) cuota_neta1,
       sum(convert(c.cont_cuota1_concepto, unsigned)) concepto_cuota1,
       sum(c.cuota1) cuota1,
       sum(c.cont_neta_2) cuota_neta2,
       sum(convert(c.cont_cuota2_concepto, unsigned)) concepto_cuota2,
       sum(c.cuota2) cuota2
  from avaluo.sim_predio p
  join avaluo.sim_contribuciones2 c
        on c.id_simulacion = p.id_simulacion
       and c.rol = p.rol 
 where p.id_simulacion = 115
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual) x10
 join (
select 20 version,
       c.cod_comuna,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.avaluo_total) avaluo_total,
       sum(c.avaluo_exento) avaluo_exento,
       sum(c.cuota_sin_benef_alza_gradual) sin_alza_gradual,
       sum(c.cuota_adicional) adicional,
       sum(c.cuota_sobretasa) sobretasa,
       sum(c.cuota_neta1) cuota_neta1,
       sum(convert(c.cuota1_concepto, unsigned)) concepto_cuota1,
       sum(c.cuota1) cuota1,
       sum(c.cuota_neta2) cuota_neta2,
       sum(convert(c.cuota2_concepto, unsigned)) concepto_cuota2,
       sum(c.cuota2) cuota2
  from avaluo20.contribucion c
 where c.id_simulacion = 52
   and c.cod_comuna in ('01201',   -- Iquique
                        '01211',   -- Alto Hospicio
                        '03201',   -- Copiapo
                        '05301',   -- Valparaiso
                        '14505')   -- Padre Hurtado)
 group by c.cod_comuna) x20
    on x20.cod_comuna = x10.cod_comuna
   and (coalesce(x20.cuota_comparacion, -1) != coalesce(x10.cuota_comparacion, -1) or
        coalesce(x20.avaluo_total, -1) != coalesce(x10.avaluo_total, -1) or
        coalesce(x20.avaluo_exento, -1) != coalesce(x10.avaluo_exento, -1) or
        coalesce(x20.sin_alza_gradual, -1) != coalesce(x10.sin_alza_gradual, -1) or
        coalesce(x20.adicional, -1) != coalesce(x10.adicional, -1) or
        coalesce(x20.sobretasa, -1) != coalesce(x10.sobretasa, -1) or
        coalesce(x20.cuota_neta1, -1) != coalesce(x10.cuota_neta1, -1) or
        coalesce(x20.cuota1, -1) != coalesce(x10.cuota1, -1) or
        coalesce(x20.cuota_neta2, -1) != coalesce(x10.cuota_neta2, -1) or
        coalesce(x20.cuota2, -1) != coalesce(x10.cuota2, -1) or
        coalesce(x20.concepto_cuota1, -1) != coalesce(x10.concepto_cuota1, -1) or
        coalesce(x20.concepto_cuota2, -1) != coalesce(x10.concepto_cuota2, -1))
 order by 1;
