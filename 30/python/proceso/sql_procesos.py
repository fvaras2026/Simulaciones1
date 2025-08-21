SQL_SELECT_PROCESOS = '''
select s.id,
       s.simulacion,
       substr(s.descripcion, 14, 20),
       s.id_param_proceso,
       s.rol,
       s.cod_comuna,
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
       s.rol,
       s.cod_comuna,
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
 where s.eac = %s
   and s.simulacion = %s
 order by s.id desc
 limit 1
'''

HEADERS_PROCESOS = [
    'id',
    'sim',
    'descripcion',
    'param',
    'rol',
    'comuna',
    'predios',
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

def crea_proceso(cursor, id_param_proceso, cambios=None):
    result = cursor.callproc('avaluo30.crea_proceso', 
                             [
                                 id_param_proceso,
                                 0, # placeholder para proceso creado
                             ])
    id_nuevo_proceso = result[1]
    return id_nuevo_proceso

def copia_proceso(cursor, id_proceso_base, id_param_proceso, cambios=None):
    result = cursor.callproc('avaluo30.copia_proceso', 
                             [
                                 id_proceso_base,
                                 id_param_proceso,
                                 0, # placeholder para proceso creado
                             ])
    id_nuevo_proceso = result[2]
    return id_nuevo_proceso
