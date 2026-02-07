SQL_SELECT_PARAM_PROCESO = '''
select id,
       nombre,
       eac,
       ano_proceso,
       ano_depreciacion,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       monto_exencion,
       -- monto_tasa_baja,
       -- exencion_plenos_derechos,
       -- cuota_base_minima,
       -- cuota_vigente_minima,
       es_simulacion0,
       exponente_calculo_coef_superficie,
       min_coef_superficie,
       usa_datos_catastro,
       usa_factor_altura,
       usa_condicion_especial_construccion,
       usa_factor_comercial,
       calcula_factor_frente_fondo,
       usa_factor_guia_terreno,
       usa_valores_indicados,
       coalesce(version_factor_superficie, 0) version_factor_superficie,
       exponente_calculo_coef_superficie
  from av30_proceso.param_proceso
 where id = %s 
 '''

SQL_SELECT_ULTIMOS_PARAM_PROCESO = '''
select id,
       nombre,
       eac,
       ano_proceso,
       ano_depreciacion,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       monto_exencion,
       -- monto_tasa_baja,
       -- exencion_plenos_derechos,
       -- cuota_base_minima,
       -- cuota_vigente_minima,
       es_simulacion0,
       exponente_calculo_coef_superficie,
       min_coef_superficie,
       usa_datos_catastro,
       usa_factor_altura,
       usa_condicion_especial_construccion,
       usa_factor_comercial,
       calcula_factor_frente_fondo,
       usa_factor_guia_terreno,
       usa_valores_indicados,
       coalesce(version_factor_superficie, 0) version_factor_superficie,
       exponente_calculo_coef_superficie
  from av30_proceso.param_proceso
 where eac = %s 
 order by id desc
 limit 10
 '''

SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO = '''
select pp.id,
       pp.nombre,
       pp.eac,
       pp.ano_proceso,
       pp.ano_depreciacion,
       pp.moneda_simulacion,
       pp.factor_terreno,
       pp.factor_construccion,
       pp.monto_exencion,
       -- pp.monto_tasa_baja,
       -- pp.exencion_plenos_derechos,
       -- pp.cuota_base_minima,
       -- pp.cuota_vigente_minima,
       pp.es_simulacion0,
       pp.exponente_calculo_coef_superficie,
       pp.min_coef_superficie,
       pp.usa_datos_catastro,
       pp.usa_factor_altura,
       pp.usa_condicion_especial_construccion,
       pp.usa_factor_comercial,
       pp.calcula_factor_frente_fondo,
       pp.usa_factor_guia_terreno,
       pp.usa_valores_indicados,
       coalesce(pp.version_factor_superficie, 0) version_factor_superficie,
       pp.exponente_calculo_coef_superficie
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso 
 where s.eac = %s
   and s.simulacion < 1000
 order by s.simulacion desc
 limit 1
'''

SQL_SELECT_PARAM_PROCESO_SIMULACION = '''
select pp.id,
       pp.nombre,
       pp.eac,
       pp.ano_proceso,
       pp.ano_depreciacion,
       pp.moneda_simulacion,
       pp.factor_terreno,
       pp.factor_construccion,
       pp.monto_exencion,
       -- pp.monto_tasa_baja,
       -- pp.exencion_plenos_derechos,
       -- pp.cuota_base_minima,
       -- pp.cuota_vigente_minima,
       pp.es_simulacion0,
       pp.exponente_calculo_coef_superficie,
       pp.min_coef_superficie,
       pp.usa_datos_catastro,
       pp.usa_factor_altura,
       pp.usa_condicion_especial_construccion,
       pp.usa_factor_comercial,
       pp.calcula_factor_frente_fondo,
       pp.usa_factor_guia_terreno,
       pp.usa_valores_indicados,
       coalesce(pp.version_factor_superficie, 0) version_factor_superficie,
       pp.exponente_calculo_coef_superficie
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso 
 where s.eac = %s
   and s.simulacion = %s
 order by s.id desc
 limit 1
'''

HEADERS_PARAM_PROCESO = [
    'id',
    'nombre',
    'eac',
    'año proc',
    'año depr',
    'mda sim',
    'f ter',
    'f cns',
    '$ exencion',
    # 'm tasa baja',
    # 'exencion PD',
    # 'cta base min',
    # 'cta vgte min',
    'sim 0?',
    'exp CSU',
    'min CSU',
    'catastro?',
    'CAL?',   # coef altura
    'CCE?',   # coef condicion especial construccion
    'CCO?',   # coef comercial
    'CFF?',   # coef frente fondo
    'CGT?',   # coef guia terreno
    'VIN?',   # valores indicados
    'VCS',    # version coef superficie
    'CS exp', # exponente coef superficie
]

def copia_param_proceso(cursor, id_param_proceso_base, nombre, cambios=None):
    result = cursor.callproc('avaluo30.copia_param_proceso', 
                             [
                                 id_param_proceso_base,
                                 0, # placeholder para param_proceso creado
                             ])
    id_nuevo_param_proceso = result[1]
    sql = 'update av30_proceso.param_proceso set nombre = %s'
    args = [nombre]
    if cambios:
        for c in cambios:
            sql += f', {c} = %s'
            args.append(cambios[c])
    sql += ' where id = %s'
    args.append(id_nuevo_param_proceso)
    cursor.execute(sql, args)
    return id_nuevo_param_proceso
