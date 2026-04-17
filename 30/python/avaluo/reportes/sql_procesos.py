SQL_SELECT_PROCESOS = '''
select s.id,
       s.simulacion,
       substr(s.descripcion, 1, 65),
       s.id_param_proceso,
       coalesce(s.rol, s.cod_comuna),
       -- s.id_conjunto_predios,
       -- s.id_catastro,
       -- s.usa_ml_construccion,
       s.id_param_coef_construccion_ml,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_construccion_altura,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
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
       coalesce(s.rol, s.cod_comuna),
       -- s.id_conjunto_predios,
       -- s.id_catastro,
       -- s.usa_ml_construccion,
       s.id_param_coef_construccion_ml,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_construccion_altura,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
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
   and s.simulacion in {simulacion}
 order by s.id desc
'''

SQL_SELECT_SIMULACION_POR_ID = '''
select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_proceso,
       coalesce(s.rol, s.cod_comuna),
       -- s.id_conjunto_predios,
       -- s.id_catastro,
       -- s.usa_ml_construccion,
       s.id_param_coef_construccion_ml,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_construccion_altura,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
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
    'proc',
    'sim',
    'descripcion',
    'param',
    'rol/cmn',
    # 'predios',
    # 'catastro',
    # 'MLC',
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

SQL_SELECT_RESULTADOS = '''
select s.simulacion,
       s.descripcion,
       pp.moneda_simulacion,
       t1.avaluo_desde exencion_habitacional,
       t2.avaluo_desde cambio_tasa,
       t1.tasa tasa1,
       t2.tasa tasa2,
       count(*),
       -- vigente
       sum(round(p.avaluo * ipc.factor_actualizacion)) avaluo_vig,
       sum(case when pae.rol is not null 
                then round(pae.avaluo_exento * ipc.factor_actualizacion)
                else round(p.avaluo_exento_dw * ipc_ex.factor_actualizacion)
           end) avaluo_exento_vig,
       sum(cs.cuota_sin_alza_gradual) cuota_neta_sin_beneficio_vig,
       -- sum(c.neta) cuota_neta_con_beneficio_vig,
       -- sum(c.total) cuota_vig,
       sum(case when coalesce(c.total, 0) > 0 then 1 else 0 end) afectos_vig,
       sum(case when coalesce(c.total, 0) > 0 then 0 else 1 end) exentos_vig,
       -- simulacion
       sum(a.avaluo) avaluo_sim,
       sum(e.avaluo_exento) avaluo_exento_sim,
       sum(cs2.cuota_semestral) cuota_neta_sin_beneficio_sim,
       -- sum(c2.neta) cuota_neta_con_beneficio_sim,
       -- sum(c2.total) cuota_sim,
       sum(case when coalesce(c2.total, 0) > 0 then 1 else 0 end) afectos_sim,
       sum(case when coalesce(c2.total, 0) > 0 then 0 else 1 end) exentos_sim
       -- sum(case when coalesce(c.total, 0) > 0 and coalesce(c2.total, 0) > 0 then 1 else 0 end) afectos_vig_sim,
       -- sum(case when coalesce(c.total, 0) = 0 and coalesce(c2.total, 0) = 0 then 1 else 0 end) exentos_vig_sim
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_simulacion.tasas t1 
        on t1.id_proceso = s.id
       and t1.cod_destino = 'H'
       and t1.avaluo_hasta is not null
  join av30_simulacion.tasas t2
        on t2.id_proceso = s.id
       and t2.cod_destino = 'H'
       and t2.avaluo_hasta is null
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = s.id_catastro
       and ccs.activo = 1
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < eac.ano
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  left join av30_catastro_ext.predio_avaluo_exento pae
        on pae.id_catastro = s.id_catastro
       and pae.rol = p.rol
  left join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol
  left join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
       and cs.rol = p.rol
  left join av30_catastro.cuota c
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1
  left join av30_simulacion.cuota_sag cs2
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
  left join av30_simulacion.cuota_semestral c2
        on c2.id_proceso = s.id
       and c2.rol = p.rol
       and c2.cuota = 1
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
 where s.eac = %s
   and s.simulacion in {simulacion}
 group by 1, 2, 3, 4, 5, 6, 7
 order by 1 desc
'''

HEADERS_RESULTADOS = [
    'sim',
    'descripcion',
    'mnd sim',
    'ex habit',
    'cmb tasa',
    'tasa 1',
    'tasa 2',
    '# predios',
    'av vig',
    'av ex vig',
    'cuota neta vig',
    '# afe vig',
    '# exe vig',
    'av sim',
    'av ex sim',
    'cuota neta sim',
    '# afe sim',
    '# exe sim',
    # '# afe vig sim',
    # '# exe vig sim',
]

# version 2:

COLUMNAS_PROCESOS = [
      # titulo, label, contenido
      ['proc',        'main',      's.id'],
      ['eac',         'eac',       'substr(s.eac, 1, 10)'],
      ['sim',         'main',      's.simulacion'],
      ['descripcion', 'main',      'substr(s.descripcion, 1, 65)'],
      ['param',       'main',      's.id_param_proceso'],
      ['rol/cmn',     'operacion', 'coalesce(s.rol, s.cod_comuna)'],
      ['predios',     'operacion', 's.id_conjunto_predios'],
      ['catastro',    'operacion', 's.id_catastro'],
      ['MLC',         'param',     's.usa_ml_construccion'],
      ['pMLC',        'param',     's.id_param_coef_construccion_ml'],
      ['pDTL',        'main',      's.id_param_datos_terreno_linea'],
      ['pDTP',        'main',      's.id_param_datos_terreno_predio'],
      ['pCAL',        'param',     's.id_param_factor_altura'],
      ['pCCA',        'main',      's.id_param_factor_construccion_altura'],
      ['pSCA',        'main',      's.id_param_sin_coef_altura'],
      ['pCCM',        'param',     's.id_param_factor_comercial'],
      ['pCDE',        'main',      's.id_param_factor_depreciacion'],
      ['pCFF',        'param',     's.id_param_factor_frente_fondo'],
      ['pCGC',        'main',      's.id_param_factor_construccion'],
      ['exp CSU',     'param',     'round(pp.exponente_calculo_coef_superficie, 3)'],
      ['min CSU',     'param',     'round(pp.min_coef_superficie, 3)'],
      ['pCSU',        'main',      's.id_param_factor_superficie'],
      ['pVCO',        'main',      's.id_param_valor_construccion'],
      ['pVTE',        'main',      's.id_param_valor_terreno'],
      ['pUBI',        'main',      's.id_param_ubicacion'],
      ['pSNE',        'main',      's.id_param_sne'],
      ['pBAM',        'main',      's.id_param_bam'],
      ['pDFL2',       'main',      's.id_param_dfl2'],
      ['TH1',         'tasas',     'coalesce(s.tasa1, pp.tasa_habitacional_tramo1)'],
      ['TH2',         'tasas',     'coalesce(s.tasa2, pp.tasa_habitacional_tramo2)'],
]

FROM_PROCESOS = '''
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
 where s.simulacion >= 0
'''

FIN_PROCESOS = '''
 order by s.eac, s.simulacion desc
 limit {num_simulaciones}
'''
