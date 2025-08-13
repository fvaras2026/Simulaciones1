SQL_SELECT_PROCESOS = '''
select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_proceso,
       -- pp.nombre,
       s.id_conjunto_predios,
       s.id_param_factor_altura,
       s.id_param_factor_comercial,
       s.id_param_factor_construccion,
       s.id_param_factor_depreciacion,
       s.id_param_factor_frente_fondo,
       s.id_param_factor_pisos,
       s.id_param_factor_superficie,
       s.id_param_valor_terreno,
       s.id_param_valor_construccion
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
 where s.eac = %s
   and s.simulacion >= 0
 order by s.simulacion desc
 limit 10
''' 

SQL_SELECT_SIMULACION = '''
select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_proceso,
       -- pp.nombre,
       s.id_conjunto_predios,
       s.id_param_factor_altura,
       s.id_param_factor_comercial,
       s.id_param_factor_construccion,
       s.id_param_factor_depreciacion,
       s.id_param_factor_frente_fondo,
       s.id_param_factor_pisos,
       s.id_param_factor_superficie,
       s.id_param_valor_terreno,
       s.id_param_valor_construccion
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso 
 where s.eac = %s
   and s.simulacion = %s
 order by s.id desc
 limit 1
'''

HEADERS_PROCESOS = [
    'id',
    'sim',
    'descripcion',
    'id param',
    # 'nombre param',
    'id predios',
    'pCAL',
    'pCCM',
    'pCCN',
    'pCDE',
    'pCFF',
    'pCPI',
    'pCSU',
    'pVTE',
    'pVCO',
]
