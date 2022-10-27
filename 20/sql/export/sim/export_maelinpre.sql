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

select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       coalesce(pre.eac_base, ' ') eac,
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(pre.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(pre.cod_ubicacion, ' '),
       coalesce(pre.avaluo_total, 0) avaluo_total,
       coalesce(pre.avaluo_exento, 0) avaluo_exento,
       case tipo_avaluo_exento when ''      then 0
                               when 'FCTR1' then 1
                               when 'FCTR2' then 2
                               else              3
       end,
       coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno, 0) avaluo_terreno,
       coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion, 0) avaluo_construccion,
       coalesce(pre.cod_exencion1, '0'),
       coalesce(pre.cod_exencion2, '0'),
       coalesce(pre.ano_exencion1, 0),
       coalesce(pre.ano_exencion2, 0),
       coalesce(cgc.cod_grupo_comunal, '0'),
       coalesce(pre.otro, ' '),
       case when pre.tipo = 'BC' then 'S' else 'N' end,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       coalesce(pre.eac_base, ' '),
       coalesce(substr(pre.rol_padre, 1, 5), '0'),
       coalesce(substr(pre.rol_padre, 6, 5), '0'),
       coalesce(substr(pre.rol_padre, 11, 5), '0'),
       coalesce(pre.num_partes, 0),
       coalesce(pre.unidades_bc_1, 0),
       coalesce(pre.unidades_bc_2, 0),
       coalesce(pre.anulacion_sobretasa, ' '),
       coalesce(pre.avaluo_global, 0),
       coalesce(pre.avaluo_global, 0),
       coalesce(pre.cod_ah, ' '),
       coalesce(pre.tipo_abandono, ' '),
       coalesce(pre.inicio_sobretasa, 0),
       coalesce(pre.fin_periodo, 0),
       coalesce(pre.factor_exencion1 * 100, 0),
       coalesce(pre.factor_exencion2 * 100, 0),
       coalesce(pre.piso_maximo, 0),
       '---' marca_municipal
       
  from avaluo20.v_ultima_simulacion s
  -- from avaluo20.proceso s
  join avaluo20.eac 
        on eac.eac = s.eac
  join avaluo20.predio pre -- predio anterior (catastro)
        on pre.id_proceso = s.id_catastro
  join avaluo20.linea lin
        on lin.id_proceso = pre.id_proceso
       and lin.rol = pre.rol
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.comuna_grupo_comunal cgc
        on cgc.id_proceso = pre.id_proceso
       and cgc.cod_comuna = pre.cod_comuna
  left join avaluo20.destino des 
        on des.cod_destino = pre.cod_destino
  left join avaluo20.eac eab
        on eab.eac = pre.eac_base
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda

 -- where sco.id = 334
 limit 20

  into outfile 'export/maelinpre.csv' 
fields terminated by '|' 
 lines terminated by '\n';
