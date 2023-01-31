select rol,
       (cuota_sin_alza_gradual / cuota_sin_alza_gradual_anterior - 1) * 100 var_ag,
       (av_afecto / av_afecto_anterior - 1) * 100 var_af
  from (
select rol,
       -- avaluo_total_anterior,
       -- avaluo_exento_anterior,
       -- avaluo_total_anterior - avaluo_exento_anterior avaluo_afecto_anterior,
       -- round((avaluo_total_anterior - avaluo_exento_anterior) * 1.042 / 200) cuota_sin_alza_gradual_anterior_calc,
       cuota_sin_alza_gradual_anterior,
       -- cuota_sin_alza_gradual_anterior / (avaluo_total_anterior - avaluo_exento_anterior) * 100 * 2 tasa
       cuota_sin_alza_gradual,
       avaluo_total_anterior_mbase - avaluo_exento_anterior_mbase av_afecto_anterior,
       avaluo_total_mbase - avaluo_exento_mbase av_afecto
  from contribucion
 where id_proceso = 524) t;
