SQL_SELECT_PARAM_COMPUESTO_ACTIVO = '''
select id,
       nombre,
       fecha_creacion,
       eac,
       coalesce(id_ref, ''),
       activo,
       descripcion,
       coalesce(tipo_moneda_montos, ''),
       coalesce(moneda_montos, '')
  from av30_proceso.param_compuesto
 where eac = %(eac)s
   and activo = 1
 order by nombre
 '''

HEADERS_PARAM_COMPUESTO = [
    'id',
    'nombre',
    'fecha creacion',
    'eac',
    'id ref',
    'activo',
    'descripcion',
    'tipo moneda montos',
    'moneda montos',
]

COLUMNAS_PARAM_COMPUESTO = [
      # titulo, label, contenido
      ['id',                 'main', 'pc.id'],
      ['nombre',             'main', 'pc.nombre'],
      ['fecha_creacion',     'main', 'pc.fecha_creacion'],
      ['eac',                'main', 'substr(pc.eac, 1, 10)'],
      ['id_ref',             'main', "coalesce(pc.id_ref, '')"],
      ['activo',             'main', 'pc.activo'],
      ['descripcion',        'main', 'pc.descripcion'],
      ['tipo_moneda_montos', 'main', "coalesce(pc.tipo_moneda_montos, '')"],
      ['moneda_montos',      'main', "coalesce(pc.moneda_montos, '')"],
]

FROM_PARAM_COMPUESTO = '''
  from av30_proceso.param_compuesto pc
 where pc.id >= 0
'''

FIN_PARAM_COMPUESTO = '''
 order by pc.eac desc, pc.nombre, pc.id desc
'''
