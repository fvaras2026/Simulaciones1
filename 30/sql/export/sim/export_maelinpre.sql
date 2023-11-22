select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac',
       'tipo_linea',
       'num_linea',
       'avaluo',
       'clase_construccion',
       'calidad_construccion',
       'ano_construccion',
       'superficie_volumen',
       'piso',
       'coef_guia_comercial',
       'coef_corrector_comercial',
       'coef_otro',
       'coef_depreciacion',
       'destino',
       'condicion_especial',
       'estado_conservacion',
       'superficie_terreno',
       'tipo_linea_terreno', -- S/T
       'cod_sector_comunal',
       'cod_exencion',
       'cod_suelo_agricola',
       'coef_guia',
       'coef_corrector',
       'frente',
       'fondo',
       'ind_geometria',
       'coef_uso_exclusivo',
       'area_homogenea',
       'coef_superficie',
       'coef_frente_fondo',
       'coef_altura',
       'coef_factor_excepcional',
       'cod_factor_excepcional'
 union all
select *
  from (
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       coalesce(p.eac_base, '') eac,
       case when l.tipo_terreno = 1 then 'T'
            when l.tipo_construccion = 1 then 'C'
            else ' '
       end tipo_linea,
       l.num_linea,
       coalesce(l.avaluo, 0) avaluo,
       coalesce(l.cod_clase, ' ') clase,
       coalesce(l.calidad, 0) calidad,
       coalesce(l.ano_construccion, 0) ano_construccion,
       case when l.tipo_construccion = 1 then coalesce(l.superficie, 0.00) else 0.00 end superficie_construccion, -- TODO: revisar!
       coalesce(l.numero_piso, 0) pisos,
       coalesce(l.factor_guia_comercial, 1.00) coef_guia_comercial,
       coalesce(l.factor_corrector_comercial, 1.00) coef_corrector_comercial,
       coalesce(l.factor_otros, 1.00) coef_otros,
       coalesce(l.factor_depreciacion, 1.000) coef_depreciacion,
       coalesce(l.cod_destino, ' ') destino,
       coalesce(l.cod_condicion, ' ') condicion_especial,
       ' ' estado_conservacion, -- TODO: revisar!
       case when l.tipo_terreno = 1 then coalesce(l.superficie, 0.00) else 0.00 end superficie_terreno, -- TODO: revisar!
       'S' tipo_linea_terreno, -- TODO: revisar!
       0 cod_sector_comunal, -- TODO: revisar!
       0 cod_exencion, -- TODO: revisar!
       ' ' cod_suelo_agricola, -- TODO: revisar!
       coalesce(l.factor_guia_terreno, 1.00) coef_guia_terreno,
       coalesce(l.factor_corrector_terreno, 1.00) coef_corrector_terreno,
       coalesce(l.frente, 0.00) frente,
       coalesce(l.fondo, 0) fondo,
       ' ' ind_geometria, -- TODO: revisar!
       0.00 coef_uso_exclusivo, -- TODO: revisar!
       coalesce(l.cod_ah, ' ') area_homogenea,
       coalesce(l.factor_superficie, 1.00) coef_superficie,
       coalesce(l.factor_frente_fondo, 1.00) coef_frente_fondo,
       coalesce(l.factor_altura, 1.00) coef_altura,
       coalesce(l.factor_excepcion, 1.00) coef_excepcion,
       coalesce(l.cod_excepcion, ' ') cod_excepcion
  from avaluo30.v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = p.rol
 order by
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       l.tipo,
       l.num_linea
       ) t
 -- where sco.id = 334
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/maelinpre.csv' 
  -- into outfile 'export/sim/maelinpre.csv' 
fields terminated by '|' 
 lines terminated by '\n';
