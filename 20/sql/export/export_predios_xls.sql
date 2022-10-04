use avaluo20;

select 'cod_comuna',
       'comuna',
       'area_homogenea',
       'manzana',
       'predio',
       'tipo',
       'padre',
       'num_linea',
       'cod_destino',
       'destino',
       'cod_ubicacion',
       'superficie',
       'pisos',
       'anulacion_sobretasa',
       'tipo_abandono',
       'fin_periodo',
       'factor_altura_ant',
       'factor_altura',
       'cod_caso_excepcional_ant',
       'cod_caso_excepcional',
       'factor_caso_excepcional_ant',
       'factor_caso_excepcional',
       'factor_frente_fondo_ant',
       'factor_frente_fondo',
       'factor_superficie_ant',
       'factor_superficie',
       'factor_guia_terreno_ant',
       'factor_guia_terreno',
       'factor_corrector_terreno_ant',
       'factor_corrector_terreno',
       'factor_terreno_utilizado_ant',
       'factor_terreno_utilizado',
       'avaluo_terreno_vigente',
       'avaluo_terreno_simulado',
       'avaluo_construccion_vigente',
       'avaluo_construccion_simulado',
       'avaluo_global_simulado',
       'avaluo_hijos_simulado',
       'bien_comun_1',
       'avaluo_total_bien_comun_1_simulado',
       'factor_prorrateo_bien_comun_1',
       'bien_comun_2',
       'avaluo_total_bien_comun_2_simulado',
       'factor_prorrateo_bien_comun_2',
       'avaluo_bienes_comunes_simulado',
       'avaluo_total_vigente',
       'avaluo_total_simulado',
       'avaluo_exento_vigente',
       'avaluo_exento_simulado',
       'factor_actualizacion_vigente_reavaluo',
       'factor_actualizacion_reavaluo_contrib'
 union all

select cod_comuna,
       nombre_comuna,
       cod_ah,
       manzana,
       predio,
       tipo,
       coalesce(padre, ''),
       coalesce(num_linea, ''),
       coalesce(cod_destino, ''),
       coalesce(destino, ''),
       coalesce(cod_ubicacion, ''),
       coalesce(superficie, ''),
       coalesce(piso_maximo, ''),
       coalesce(anulacion_sobretasa, ''),
       coalesce(tipo_abandono, ''),
       coalesce(fin_periodo, ''),
       coalesce(factor_altura_ant, ''),
       coalesce(factor_altura, ''),
       coalesce(cod_excepcion_ant, ''),
       coalesce(cod_excepcion, ''),
       coalesce(factor_excepcion_ant, ''),
       coalesce(factor_excepcion, ''),
       coalesce(factor_frente_fondo_ant, ''),
       coalesce(factor_frente_fondo, ''),
       coalesce(factor_superficie_ant, ''),
       coalesce(factor_superficie, ''),
       coalesce(factor_guia_terreno_ant, ''),
       coalesce(factor_guia_terreno, ''),
       coalesce(factor_corrector_terreno_ant, ''),
       coalesce(factor_corrector_terreno, ''),
       case factor_terreno_utilizado_ant 
           when 'dos' then 'caso excepcional, frente fondo * superficie'
           when 'exc' then 'caso excepcional'
           when 'ffs' then 'frente fondo * superficie'
           else ''
       end,
       case factor_terreno_utilizado
           when 'dos' then 'caso excepcional, frente fondo * superficie'
           when 'exc' then 'caso excepcional'
           when 'ffs' then 'frente fondo * superficie'
           else ''
       end,
       coalesce(avaluo_terreno_anterior, ''),
       coalesce(avaluo_terreno, ''),
       coalesce(avaluo_construccion_anterior, ''),
       coalesce(avaluo_construccion, ''),
       coalesce(avaluo_global, ''),
       coalesce(avaluo_partes, ''),
       coalesce(bc1_rol, ''),
       coalesce(bc1_avaluo_total, ''),
       coalesce(bc1_factor_prorrateo, ''),
       coalesce(bc2_rol, ''),
       coalesce(bc2_avaluo_total, ''),
       coalesce(bc2_factor_prorrateo, ''),
       coalesce(avaluo_bienes_comunes, ''),
       coalesce(avaluo_total_anterior, ''),
       coalesce(avaluo_total, ''),
       coalesce(avaluo_exento_anterior, ''),
       coalesce(avaluo_exento, ''),
       coalesce(f_vig_rea, 1),
       coalesce(f_rea_con, 1)

  from v_detalle_predios
 -- where id_proceso in (select id from v_ultima_simulacion)
 where id_proceso = 334

  -- into outfile 'export/predios_detalle_sim0_dep2022.csv' 
  -- into outfile 'export/predios_detalle_sim1_dep2023.csv' 
  -- into outfile 'export/predios_detalle_sim2_dep2023_sin_ff.csv'
  into outfile 'export/predios_detalle_sim3_dep2023_ajter_07.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
