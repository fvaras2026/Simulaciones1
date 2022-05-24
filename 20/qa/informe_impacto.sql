-- query que genera filas 2 a 9
select simulacion,
       tasa_mayor,
       tasa_menor,
       factor_linea_terreno,
       factor_linea_construccion,
       1 as fator_ajuste_avaluo_global, -- TODO: ver esto!
       avaluo_exento_hab,
       avaluo_cambio_tasa
  from simulacion
 where simulacion = 98;

-- query que genera filas 12 a 14, columna "vigente"
select sum(round(e.factor_actualizacion * p.avaluo_total)) avaluo_total,              -- fila 12
       sum(round(e.factor_actualizacion * p.avaluo_terreno)) avaluo_terreno,          -- fila 13
       sum(round(e.factor_actualizacion * p.avaluo_construccion)) avaluo_construccion -- fila 14
  from avaluo20.predio p
  join avaluo20.simulacion s on s.id = p.id_simulacion
  join avaluo20.eac on eac.eac = s.eac
  join avaluo20.eac_base e on e.eac_base = p.eac_base
 where p.id_simulacion = 7
   and p.ano_vigencia_desde < 2022 -- eac.ano
   -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
   and p.num_predio < '70000';

-- query que genera filas 12 a 14, columna "simulado"
select sum(p.avaluo_total_externo) avaluo_total,             -- fila 12, con error 0.00000015% en prueba
       sum(p.avaluo_lineas_terreno) avaluo_terreno,          -- fila 13
       sum(p.avaluo_lineas_construccion) avaluo_construccion -- fila 14
  from sim_predio p
 where p.id_simulacion = 101
   and p.ano_vigencia_desde < 2022 -- eac.ano
   -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
   and p.num_predio_actual < '70000';

-- query que genera filas 16 y 17
select sum(c.cnt_pre_cuota_compara) cuota_comparacion, -- cuota comparacion, columna "vigente" (fila 17)
       sum(c.cnt_pre_neta) cuota_neta_vigente,         -- contribucion neta, columna "vigente" (fila 16)
       sum(c.cont_neta_1_final) cuota_neta_simulada    -- contribucion neta, columna "simulado" (filas 16 y 17)
  from sim_contribuciones2 c
  join sim_predio p
        on p.id_simulacion = 101
       and p.rol = c.rol
       and p.ano_vigencia_desde < 2022 -- eac.ano
       -- and p.tipo not in ('PA', 'BC') -- importante omitir esta condicion para calzar con Informática
                                         -- (quizas esto refleje un error de Informatica)
 where c.id_simulacion = 101;
