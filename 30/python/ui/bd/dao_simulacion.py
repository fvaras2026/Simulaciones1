_SQL_CONSOLIDA_SIMULACIONES_TOTALES = r'''
insert into av30_simulacion_ext.simulacion_resumen (
       id_proceso,
       simulacion,
       descripcion,
       moneda_eac,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       tasa,
       num_predios,
       num_predios_afectos_vig,
       num_predios_afectos_sim,
       avaluo_terreno_vig,
       avaluo_construccion_vig,
       avaluo_total_vig,
       avaluo_exento_vig,
       avaluo_terreno_sim,
       avaluo_construccion_sim,
       avaluo_bc_sim,
       avaluo_total_sim,
       avaluo_exento_sim,
       cuota_comparacion,
       cuota_neta_1,
       num_predios_alza_gradual)
select s.id,
       s.simulacion,
       s.descripcion,
       eac.moneda,
       pp.moneda_simulacion,
       pp.factor_terreno,
       pp.factor_construccion,
       s.tasa,
       count(*) num_predios,
       sum(case when c01.total > 0 then 1 else 0 end) cnt_afectos_vig,
       sum(case when cs1.total > 0 then 1 else 0 end) cnt_afectos_sim,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           p.avaluo_terreno)) avaluo_terreno_vig,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           p.avaluo_construccion)) avaluo_construccion_vig,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           p.avaluo)) avaluo_total_vig,
       sum(round(
           coalesce(ipc_sim.factor_actualizacion, 1.0) *
           round(
           p.avaluo_exento_dw *
           case when p.moneda_avaluo_exento_dw = eac.moneda 
                then 1.0 
                else coalesce(ipc_av_ex_vigente.factor_actualizacion, 1.0) 
           end
           ))) as avaluo_exento_vig,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo_terreno)) avaluo_terreno_sim,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo_construccion)) avaluo_construccion_sim,
       coalesce(
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo_bienes_comunes)), 0) avaluo_bienes_comunes_sim,
       coalesce(
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo)), 0) avaluo_total_sim,
       coalesce(
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spe.avaluo_exento)), 0) avaluo_exento_sim,
       coalesce(
       sum(cb.cuota_comparacion), 0) cuota_comparacion,
       coalesce(
       sum(cs1.neta), 0) cuota_neta_1,
       coalesce(
       sum(case when cs1.concepto = '2' then 1 else 0 end), 0) cnt_alza_gradual
  from av30_proceso.proceso s
  join av30_proceso.eac eac on eac.eac = s.eac
  join av30_proceso.param_proceso pp on pp.id = s.id_param_proceso 
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.predio sp on sp.id_proceso = s.id_avaluo and sp.rol = p.rol
  left join av30_simulacion_ext.simulacion_resumen sr
        on sr.id_proceso = s.id
  left join av30_simulacion.predio_avaluo spa on spa.id_proceso = s.id_avaluo and spa.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento spe on spe.id_proceso = s.id_avaluo and spe.rol = p.rol
  left join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  left join av30_catastro.cuota c01
        on c01.id_catastro_cuota = cc.id
       and c01.rol = p.rol
       and c01.num_cuota = 1
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and coalesce(cs1.es_futuro, 0) = 0  
       and cs1.cuota = 1
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
       and ipc_av_ex_vigente.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_sim
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = pp.moneda_simulacion 
 where s.eac = %s
   and s.tipo = 'simulacion'
   and sr.id_proceso is null
 group by 1, 2, 3, 4, 5, 6, 7
'''

_SQL_SELECT_SIMULACIONES = r'''
select simulacion,
       descripcion,
       moneda_eac,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       tasa,
       num_predios,
       num_predios_afectos_vig,
       num_predios_afectos_sim,
       avaluo_terreno_vig,
       avaluo_construccion_vig,
       avaluo_total_vig,
       avaluo_exento_vig,
       avaluo_terreno_sim,
       avaluo_construccion_sim,
       avaluo_bc_sim,
       avaluo_total_sim,
       avaluo_exento_sim,
       cuota_comparacion,
       cuota_neta_1,
       num_predios_alza_gradual
  from av30_simulacion_ext.simulacion_resumen
 order by 1 desc
'''

def get_simulaciones(connection, cursor, eac, as_dict=True):
    cursor.execute(_SQL_CONSOLIDA_SIMULACIONES_TOTALES, (eac, ))
    connection.commit()

    cursor.execute(_SQL_SELECT_SIMULACIONES)

    result = []
    for s in cursor.fetchall():
        row = []
        if as_dict:
            row = {}

        def add_column(name, value):
            if as_dict:
                row[name] = value
            else:
                row.append(value)

        add_column('simulacion',                int(s[0]))
        add_column('descripcion',               s[1])
        add_column('moneda_eac',                int(s[2]))
        add_column('moneda_simulacion',         int(s[3]))
        add_column('factor_terreno',            s[4])
        add_column('factor_construccion',       s[5])
        add_column('tasa',                      s[6])
        add_column('num_predios',               int(s[7]))
        add_column('num_predios_afectos_vig',   int(s[8]))
        add_column('prc_predios_exentos_vig',   int(s[8]) / int(s[7]))
        add_column('num_predios_afectos_sim',   int(s[9]))
        add_column('prc_predios_exentos_sim',   int(s[9]) / int(s[7]))
        add_column('avaluo_terreno_vig',        int(s[10]))
        add_column('avaluo_construccion_vig',   int(s[11]))
        add_column('avaluo_total_vig',          int(s[12]))
        add_column('avaluo_exento_vig',         int(s[13]))
        add_column('avaluo_terreno_sim',        int(s[14]))
        add_column('avaluo_construccion_sim',   int(s[15]))
        add_column('avaluo_bienes_comunes_sim', int(s[16]))
        add_column('avaluo_total_sim',          int(s[17]))
        add_column('avaluo_exento_sim',         int(s[18]))
        add_column('prc_var_avaluo_total',      int(s[17]) / int(s[12]) - 1)
        add_column('prc_var_avaluo_exento',     int(s[18]) / int(s[13]) - 1)
        add_column('cuota_comparacion',         int(s[19]))
        add_column('cuota_neta_1',              int(s[20]))
        add_column('prc_var_giro',              int(s[20]) / int(s[19]) - 1)
        add_column('num_predios_alza_gradual',  int(s[21]))
        add_column('prc_predios_alza_gradual',  int(s[21]) / int(s[7]))

        result.append(row)

    return result

_SQL_SELECT_PARAM_SIMULACION = '''
select pp.nombre,
       pp.factor_terreno,
       pp.factor_construccion,
       pp.ano_proceso,
       pp.moneda_simulacion,
       pp.exponente_calculo_coef_superficie,
       pp.exencion_plenos_derechos,
       pp.moneda_exencion_plenos_derechos,
       pp.cuota_base_minima,
       pp.moneda_cuota_base_minima,
       pp.cuota_vigente_minima,
       pp.moneda_cuota_vigente_minima,
       pp.tasa_habitacional_tramo1,
       pp.tasa_habitacional_tramo2
  from av30_proceso.proceso s 
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
 where s.eac = %s
   and s.simulacion < 1000
 order by s.simulacion desc 
 limit 1
'''

_SQL_SELECT_TASA_SIMULACION = '''
select tasa 
  from av30_proceso.proceso 
 where eac=%s 
 order by id desc 
 limit 1
'''
def get_param_simulacion(cursor, eac):
    cursor.execute(_SQL_SELECT_PARAM_SIMULACION, (eac, ))
    param = cursor.fetchone()

    cursor.execute(_SQL_SELECT_TASA_SIMULACION, (eac, ))
    tasa = cursor.fetchone()

    d = {}
    # TODO: mejorar programacion!
    d['nombre']                            = param[0]
    d['factor_terreno']                    = param[1]
    d['factor_construccion']               = param[2]
    d['ano_proceso']                       = int(param[3]) if param[3] else None
    d['moneda_simulacion']                 = int(param[4]) if param[4] else None
    d['exponente_calculo_coef_superficie'] = float(param[5]) if param[5] else None
    d['exencion_plenos_derechos']          = int(param[6]) if param[6] else None
    d['moneda_exencion_plenos_derechos']   = int(param[7]) if param[7] else None
    d['cuota_base_minima']                 = int(param[8]) if param[8] else None
    d['moneda_cuota_base_minima']          = int(param[9]) if param[9] else None
    d['cuota_vigente_minima']              = int(param[10]) if param[10] else None
    d['moneda_cuota_vigente_minima']       = int(param[11]) if param[11] else None
    d['tasa_habitacional_tramo1']          = int(param[12]) if param[12] else None
    d['tasa_habitacional_tramo2']          = int(param[13]) if param[13] else None
    d['tasa']                              = tasa[0]

    return d

_SQL_INSERT_PARAM_PROCESO_BAK = '''
insert into av30_proceso.param_proceso(
    nombre,
    eac,
    es_simulacion0,
    factor_terreno,
    factor_construccion,
    ano_proceso,
    moneda_simulacion,
    exencion_plenos_derechos,
    moneda_exencion_plenos_derechos,
    cuota_base_minima,
    moneda_cuota_base_minima,
    usa_datos_catastro,
    calcula_factor_frente_fondo,
    cuota_vigente_minima,
    moneda_cuota_vigente_minima
)
values (
    %(nombre)s,
    %(eac)s,
    0,
    %(factor_terreno)s,
    %(factor_construccion)s,
    %(ano_proceso)s,
    %(moneda_simulacion)s,
    %(exencion_plenos_derechos)s,
    %(moneda_exencion_plenos_derechos)s,
    %(cuota_base_minima)s,
    %(moneda_cuota_base_minima)s,
    0,
    0,
    %(cuota_vigente_minima)s,
    %(moneda_cuota_vigente_minima)s
)
'''

_SQL_INSERT_PARAM_PROCESO_ALT1 = '''
insert into av30_proceso.param_proceso(
       nombre,
       eac,
       es_simulacion0,
       factor_terreno,
       factor_construccion,
       ano_proceso,
       ano_depreciacion,
       moneda_simulacion,
       exencion_plenos_derechos,
       moneda_exencion_plenos_derechos,
       cuota_base_minima,
       moneda_cuota_base_minima,
       usa_datos_catastro,
       calcula_factor_frente_fondo,
       cuota_vigente_minima,
       moneda_cuota_vigente_minima,
       usa_datos_catastro,
       usa_condicion_especial_construccion,
       usa_factor_comercial,
       usa_factor_guia_terreno,
       usa_valores_indicados,
       calcula_factor_frente_fondo,
       calcula_monto_exencion
)
select %(nombre)s,
       %(eac)s,
       0, -- es_simulacion0
       %(factor_terreno)s,
       %(factor_construccion)s,
       %(ano_proceso)s,
       pp.ano_depreciacion,
       %(moneda_simulacion)s,
       %(exencion_plenos_derechos)s,
       %(moneda_exencion_plenos_derechos)s,
       %(cuota_base_minima)s,
       %(moneda_cuota_base_minima)s,
       pp.cuota_vigente_minima,
       pp.moneda_cuota_vigente_minima,
       pp.usa_datos_catastro,
       pp.usa_condicion_especial_construccion,
       pp.usa_factor_comercial,
       pp.usa_factor_guia_terreno,
       pp.usa_valores_indicados,
       pp.calcula_factor_frente_fondo,
       pp.calcula_monto_exencion
  from av30_proceso.proceso s 
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
 where s.eac = '19' -- por ahora en duro
   and s.simulacion < 1000
 order by s.simulacion desc 
 limit 1
'''

_SQL_INSERT_PARAM_PROCESO = '''
insert into av30_proceso.param_proceso(
       nombre,
       eac,
       es_simulacion0,
       factor_terreno,
       factor_construccion,
       ano_proceso,
       ano_depreciacion,
       moneda_simulacion,
       exponente_calculo_coef_superficie,
       exencion_plenos_derechos,
       moneda_exencion_plenos_derechos,
       cuota_base_minima,
       moneda_cuota_base_minima,
       cuota_vigente_minima,
       moneda_cuota_vigente_minima,
       usa_datos_catastro,
       usa_condicion_especial_construccion,
       usa_factor_altura,
       usa_factor_comercial,
       usa_factor_guia_terreno,
       usa_valores_indicados,
       calcula_factor_frente_fondo,
       -- calcula_monto_exencion,
       tasa_habitacional_tramo1,
       tasa_habitacional_tramo2
)
select %(nombre)s,
       %(eac)s,
       0, -- es_simulacion0
       %(factor_terreno)s,
       %(factor_construccion)s,
       %(ano_proceso)s,
       pp.ano_depreciacion,
       %(moneda_simulacion)s,
       %(exponente_calculo_coef_superficie)s,
       %(exencion_plenos_derechos)s,
       %(moneda_exencion_plenos_derechos)s,
       %(cuota_base_minima)s,
       %(moneda_cuota_base_minima)s,
       pp.cuota_vigente_minima,
       pp.moneda_cuota_vigente_minima,
       pp.usa_datos_catastro,
       pp.usa_condicion_especial_construccion,
       pp.usa_factor_altura,
       pp.usa_factor_comercial,
       pp.usa_factor_guia_terreno,
       pp.usa_valores_indicados,
       pp.calcula_factor_frente_fondo,
       -- pp.calcula_monto_exencion,
       -- TODO: por ahora copiamos las tasas desde la bd, hay que traerlas desde param!
       pp.tasa_habitacional_tramo1,
       pp.tasa_habitacional_tramo2
  from av30_proceso.param_proceso pp 
 where pp.eac = '19' -- por ahora en duro
   and pp.nombre = 'default'
'''

def insert_param_proceso(cursor, **param):
    '''
             valores = {'nombre':                            p_nombre_param, 
                        'eac':                               reav_config.eac,
                        'factor_terreno':                    factor_terreno,
                        'factor_construccion':               factor_construccion,
                        'ano_proceso':                       param_ultima_simulacion['ano_proceso'],
                        'moneda_simulacion':                 param_ultima_simulacion['moneda_simulacion'],
                        'exponente_calculo_coef_superficie': param_ultima_simulacion['exponente_calculo_coef_superficie'],
                        'exencion_plenos_derechos':          exencion_plenos_derechos,
                        'moneda_exencion_plenos_derechos':   param_ultima_simulacion['moneda_exencion_plenos_derechos'],
                        'cuota_base_minima':                 cuota_base_minima,
                        'moneda_cuota_base_minima':          param_ultima_simulacion['moneda_cuota_base_minima'],
                        'cuota_vigente_minima':              param_ultima_simulacion['cuota_vigente_minima'],
                        'moneda_cuota_vigente_minima':       param_ultima_simulacion['moneda_cuota_vigente_minima'],
                       }
    '''
    cursor.execute(_SQL_INSERT_PARAM_PROCESO, param)

_SQL_SIM_CONTEMPLA_PROCESO_SUELO = r'''
select ts.procesa_suelo
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_proceso.tipo_serie ts 
        on ts.codigo = eac.serie 
       and ts.detalle = eac.detalle 
 where s.eac = %(eac)s
   and s.simulacion =  %(simulacion)s
'''

def contempla_proceso_suelo(cursor, eac, simulacion):
    cursor.execute(_SQL_SIM_CONTEMPLA_PROCESO_SUELO, {'eac': eac, 'simulacion': simulacion})
    return cursor.fetchone()[0] == 1

_SQL_SIM_CONTEMPLA_PROCESO_TERRENO = r'''
select ts.procesa_terreno
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_proceso.tipo_serie ts 
        on ts.codigo = eac.serie 
       and ts.detalle = eac.detalle 
 where s.eac = %(eac)s
   and s.simulacion =  %(simulacion)s
'''

def contempla_proceso_terreno(cursor, eac, simulacion):
    cursor.execute(_SQL_SIM_CONTEMPLA_PROCESO_TERRENO, {'eac': eac, 'simulacion': simulacion})
    return cursor.fetchone()[0] == 1


if __name__ == '__main__':
    import bd_connection
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            print(contempla_proceso_terreno(cursor, '18', 9))
