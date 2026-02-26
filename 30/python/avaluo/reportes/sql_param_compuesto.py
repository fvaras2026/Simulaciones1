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
