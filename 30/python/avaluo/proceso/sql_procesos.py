SQL_SELECT_PROCESOS = '''
select s.id,
       s.simulacion,
       substr(s.descripcion, 1, 65),
       s.id_param_proceso,
       s.rol,
       s.cod_comuna,
       s.id_conjunto_predios,
       s.id_catastro,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_construccion_altura,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
       -- s.id_param_factor_superficie,
       s.id_param_sin_coef_altura,
       s.id_param_valor_construccion,
       s.id_param_valor_terreno,
       s.id_param_ubicacion,
       s.id_param_sne,
       s.id_param_bam
  from av30_proceso.proceso s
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
       s.id_catastro,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_construccion_altura,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
       -- s.id_param_factor_superficie,
       s.id_param_sin_coef_altura,
       s.id_param_valor_construccion,
       s.id_param_valor_terreno,
       s.id_param_ubicacion,
       s.id_param_sne,
       s.id_param_bam
  from av30_proceso.proceso s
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
       s.id_catastro,
       s.id_param_datos_terreno_linea,
       s.id_param_datos_terreno_predio,
       -- s.id_param_factor_altura,
       s.id_param_factor_construccion_altura,
       s.id_param_sin_coef_altura,
       -- s.id_param_factor_comercial,
       s.id_param_factor_depreciacion,
       -- s.id_param_factor_frente_fondo,
       s.id_param_factor_construccion,
       -- s.id_param_factor_superficie,
       s.id_param_sin_coef_altura,
       s.id_param_valor_construccion,
       s.id_param_valor_terreno,
       s.id_param_ubicacion,
       s.id_param_sne,
       s.id_param_bam
  from av30_proceso.proceso s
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
    'id catastro',
    'pDTL',
    'pDTP',
    # 'pCAL',
    'pCCA',
    'pSCA',
    # 'pCCM',
    'pCDE',
    # 'pCFF',
    'pCGC',
    # 'pCSU',
    'pSCA',
    'pVCO',
    'pVTE',
    'pUBI',
    'pSNE',
    'pBAM',
]

SQL_SELECT_ULTIMA_SIMULACION = '''
select max(s.simulacion)
  from av30_proceso.proceso s
 where s.eac = %s
'''

def crea_proceso(cursor, id_param_proceso):
    result = cursor.callproc('avaluo30.crea_proceso', 
                             [
                                 id_param_proceso,
                                 0, # placeholder para proceso creado
                             ])
    id_nuevo_proceso = result[1]
    
    return id_nuevo_proceso

def copia_proceso(cursor, id_proceso_base, id_param_proceso):
    result = cursor.callproc('avaluo30.copia_proceso', 
                             [
                                 id_proceso_base,
                                 id_param_proceso,
                                 0, # placeholder para proceso creado
                             ])
    id_nuevo_proceso = result[2]

    return id_nuevo_proceso

def update_proceso(cursor, id_proceso, cambios):
    if not cambios:
        return
  
    sql = 'update av30_proceso.proceso set'
    args = []
    delim = ''
    for c in cambios:
        sql += f'{delim} {c} = %s'
        delim = ','
        args.append(cambios[c])
    sql += ' where id = %s'
    args.append(id_proceso)
    cursor.execute(sql, args)

_SQL_UPDATE_DESCRIPCION_PROCESO = '''
update av30_proceso.proceso
   set descripcion = %(descripcion)s 
 where id = %(id)s 
'''

def set_descripcion_proceso(cursor, id_proceso, descripcion):
    cursor.execute(_SQL_UPDATE_DESCRIPCION_PROCESO, 
                   {
                       'id': id_proceso,
                       'descripcion': descripcion
                   })

def select_ultima_simulacion(cursor, eac):
    cursor.execute(SQL_SELECT_ULTIMA_SIMULACION, (eac,))
    row = cursor.fetchone()
    if row is not None:
        return row[0]
    else:
        return None

def simula(cursor, id_proceso):
    registra_tareas = 1 # ver si esta funcion es invocada tambien desde optimizacion,
                        # si asi fuera hay que agregar un parametro
                        # para no registrar tareas desde optimizacion
    cursor.callproc('avaluo30.simula', [id_proceso, registra_tareas])
