select pi.rol,
       pi.tipo tipo_i,
       pa.tipo tipo_a,
       pi.cod_destino destino_i,
       pa.cod_destino destino_a,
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
       pa.afecto afecto_a
  from sim_predio pa
  join sim_predio pi
        on pi.id_simulacion = 34
       and pi.cod_comuna = '13101'
       and pi.rol = pa.rol
 where pa.id_simulacion = 37
   and pa.cod_comuna = '13101'
   and (pa.avaluo_exento > 0 or pi.avaluo_exento > 0);
   
select pa.rol,
       pa.tipo tipo,
       pa.cod_destino destino,
       pi.avaluo_total avaluo_total_i,
       pa.avaluo_total avaluo_total_a,
       pi.avaluo_exento avaluo_exento_i,
       pa.avaluo_exento avaluo_exento_a,
       abs(
         (pi.avaluo_total - pi.avaluo_exento)
       - (pa.avaluo_total - pa.avaluo_exento))
       as dif
  from sim_predio pa
  join sim_predio pi
        on pi.id_simulacion = 34
       and pi.cod_comuna = '13101'
       and pi.rol = pa.rol
 where pa.id_simulacion = 37
   and pa.cod_comuna = '13101'
   and (pa.avaluo_exento > 0 or pi.avaluo_exento > 0)
 order by abs(
         (pi.avaluo_total - pi.avaluo_exento)
       - (pa.avaluo_total - pa.avaluo_exento)) desc
 limit 1000;
