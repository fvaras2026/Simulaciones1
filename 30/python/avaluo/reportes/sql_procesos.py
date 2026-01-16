SQL_SELECT_PROCESOS = '''
select s.id,
       s.simulacion,
       substr(s.descripcion, 1, 65),
       s.id_param_proceso,
       s.rol,
       s.cod_comuna,
       s.id_conjunto_predios,
       -- s.id_catastro,
       s.usa_ml_construccion,
       s.id_param_coef_construccion_ml,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_pisos,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
       -- coalesce(pp.version_factor_superficie, case when s.id_param_factor_superficie is null then 2 else 1 end),
       round(pp.exponente_calculo_coef_superficie, 3),
       round(pp.min_coef_superficie, 3),
       -- s.id_param_factor_superficie,
       s.id_param_valor_construccion,
       s.id_param_valor_terreno,
       s.id_param_ubicacion,
       s.id_param_sne,
       s.id_param_bam,
       s.id_param_dfl2
       -- s.tasa_baja,
       -- s.tasa
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
 where s.eac = %s
   -- and s.simulacion between 0 and 99
 order by s.simulacion desc
 limit 10
''' 

SQL_SELECT_SIMULACION = '''
select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_proceso,
       s.rol,
       s.cod_comuna,
       s.id_conjunto_predios,
       -- s.id_catastro,
       s.usa_ml_construccion,
       s.id_param_coef_construccion_ml,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_pisos,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
       -- coalesce(pp.version_factor_superficie, case when s.id_param_factor_superficie is null then 2 else 1 end),
       round(pp.exponente_calculo_coef_superficie, 3),
       round(pp.min_coef_superficie, 3),
       -- s.id_param_factor_superficie,
       s.id_param_valor_construccion,
       s.id_param_valor_terreno,
       s.id_param_ubicacion,
       s.id_param_sne,
       s.id_param_bam,
       s.id_param_dfl2
       -- s.tasa_baja,
       -- s.tasa
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
 where s.eac = %s
   and s.simulacion = %s
 order by s.id desc
 limit 1
'''

SQL_SELECT_SIMULACION_POR_ID = '''
select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_proceso,
       s.rol,
       s.cod_comuna,
       s.id_conjunto_predios,
       -- s.id_catastro,
       s.usa_ml_construccion,
       s.id_param_coef_construccion_ml,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_pisos,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
       -- coalesce(pp.version_factor_superficie, case when s.id_param_factor_superficie is null then 2 else 1 end),
       round(pp.exponente_calculo_coef_superficie, 3),
       round(pp.min_coef_superficie, 3),
       -- s.id_param_factor_superficie,
       s.id_param_valor_construccion,
       s.id_param_valor_terreno,
       s.id_param_ubicacion,
       s.id_param_sne,
       s.id_param_bam,
       s.id_param_dfl2
       -- s.tasa_baja,
       -- s.tasa
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
 where s.id = %s
'''

HEADERS_PROCESOS = [
    'id',
    'sim',
    'descripcion',
    'param',
    'rol',
    'comuna',
    'predios',
    # 'catastro',
    'MLC',
    'pMLC',
    'pDTL',
    'pDTP',
    # 'pCAL',
    'pCCA',
    'pSCA',
    # 'pCCM',
    'pCDE',
    # 'pCFF',
    'pCGC',
    # 'vCSU',
    'exp CSU',
    'min CSU',
    # 'pCSU',
    'pVCO',
    'pVTE',
    'pUBI',
    'pSNE',
    'pBAM',
    'pDFL2',
    # 'TH1',
    # 'TH2',
]