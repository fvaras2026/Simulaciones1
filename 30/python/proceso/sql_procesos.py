SQL_SELECT_PROCESOS = '''
select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_proceso,
       -- pp.nombre,
       s.id_conjunto_predios,
       id_param_factor_altura,
       id_param_factor_comercial,
       id_param_factor_construccion,
       id_param_factor_depreciacion,
       id_param_factor_frente_fondo,
       id_param_factor_pisos,
       id_param_factor_superficie,
       id_param_valor_terreno,
       id_param_valor_construccion
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
 where s.eac = %s
   and s.simulacion >= 0
 order by s.simulacion desc
 limit 10
''' 

HEADERS_PROCESOS = [
    'id',
    'sim',
    'descripcion',
    'id param',
    # 'nombre param',
    'id predios',
    'p CAL',
    'p CCM',
    'p CCN',
    'p CDE',
    'p CFF',
    'p CPI',
    'p CSU',
    'p VTE',
    'p VCO',
]
