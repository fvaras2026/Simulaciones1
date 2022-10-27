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
select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       coalesce(pre.eac_base, ' ') eac,
       case when lin.tipo_terreno = 1 then 'T'
            when lin.tipo_construccion = 1 then 'C'
            else ' '
       end tipo_linea,
       lin.num_linea,
       coalesce(lin.avaluo, 0) avaluo,
       coalesce(lin.cod_clase, ' ') clase,
       coalesce(lin.calidad, 0) calidad,
       coalesce(lin.ano_construccion, 0) ano_construccion,
       case when lin.tipo_construccion = 1 then coalesce(lin.superficie, 0.00) else 0.00 end superficie_construccion, -- TODO: revisar!
       coalesce(lin.numero_piso, 0) pisos,
       
       coalesce(lin.factor_guia_comercial, 1.00) coef_guia_comercial,
       coalesce(lin.factor_corrector_comercial, 1.00) coef_corrector_comercial,
       coalesce(lin.factor_otros, 1.00) coef_otros,
       coalesce(lin.factor_depreciacion, 1.000) coef_depreciacion,
       coalesce(lin.cod_destino, ' ') destino,
       coalesce(lin.cod_condicion, ' ') condicion_especial,
       ' ' estado_conservacion, -- TODO: revisar!
       case when lin.tipo_terreno = 1 then coalesce(lin.superficie, 0.00) else 0.00 end superficie_terreno, -- TODO: revisar!
       
       'S' tipo_linea_terreno, -- TODO: revisar!
       0 cod_sector_comunal, -- TODO: revisar!
       0 cod_exencion, -- TODO: revisar!
       ' ' cod_suelo_agricola, -- TODO: revisar!
       coalesce(lin.factor_guia_terreno, 1.00) coef_guia_terreno,
       coalesce(lin.factor_corrector_terreno, 1.00) coef_corrector_terreno,
       coalesce(lin.frente, 0.00) frente,
       coalesce(lin.fondo, 0) fondo,
       ' ' ind_geometria, -- TODO: revisar!
       0.00 coef_uso_exclusivo, -- TODO: revisar!
       coalesce(lin.cod_ah, ' ') area_homogenea,
       coalesce(lin.factor_superficie, 1.00) coef_superficie,
       coalesce(lin.factor_frente_fondo, 1.00) coef_frente_fondo,
       coalesce(lin.factor_altura, 1.00) coef_altura,
       coalesce(lin.factor_excepcion, 1.00) coef_excepcion,
       coalesce(lin.cod_excepcion, ' ') cod_excepcion

  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso s -- proceso avaluo
        on s.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.predio pre
        on pre.id_proceso = s.id
  join avaluo20.linea lin
        on lin.id_proceso = pre.id_proceso
       and lin.rol = pre.rol

 order by
       pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       lin.tipo,
       lin.num_linea
       ) t
       
 -- where sco.id = 334
 limit 20

  into outfile 'export/simlinpre.csv' 
fields terminated by '|' 
 lines terminated by '\n';
