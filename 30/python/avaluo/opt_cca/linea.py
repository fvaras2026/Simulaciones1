from .print_duracion import print_duracion

_RECALCULA_LINEA_CONSTRUCCION = '''
insert into av30_opt_cca.linea_avaluo (
       id_proceso,
       piso,
       iteracion,
       rol,
       num_linea,
       superficie,
       factor_grupo_comunal,
       factor_condicion,
       factor_corrector_comercial,
       factor_depreciacion,
       factor_guia_comercial,
       factor_otros,
       factor_construccion_altura,
       valor_unitario,
       factor_actualizacion
)
select i.id_proceso,
       i.piso,
       i.iteracion,
       l.rol,
       l.num_linea,
       c.superficie,
       l.factor_grupo_comunal,
       l.factor_condicion,
       l.factor_corrector_comercial,
       l.factor_depreciacion,
       l.factor_guia_comercial,
       l.factor_otros,
       case when c.cod_clase in ('A', 'B', 'C', 'E', 'F', 'G', 'K', 'L') 
             and c.calidad between 1 and 5
            then i.factor_construccion_altura
            else l.factor_construccion_altura 
       end,
       a.valor_unitario,
       a.factor_actualizacion
  from av30_opt_cca.proceso_piso_iteracion i
  join av30_opt_cca.linea_c c
        on c.id_proceso = i.id_proceso
       and c.piso = i.piso
  join av30_opt_cca.linea_f l
        on l.id_proceso = i.id_proceso
       and l.piso = i.piso
       and l.rol = c.rol
       and l.num_linea = c.num_linea
  join av30_opt_cca.linea_a a
        on a.id_proceso = i.id_proceso
       and a.piso = i.piso
       and a.rol = c.rol
       and a.num_linea = c.num_linea
 where i.id_proceso = %(id_proceso_optimizacion)s
   and i.piso = %(piso)s
   and i.iteracion = %(iteracion)s 
'''

@print_duracion
def procesa_lineas(connection, id_proceso_optimizacion, piso, iteracion):
    # recalcula linea_construccion
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_LINEA_CONSTRUCCION, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()

'''
_RECALCULA_AVALUO_LINEAS = 
insert into av30_opt_cca.linea_avaluo (
       id_proceso,
       piso,
       iteracion,
       rol,
       num_linea,
       superficie,
       valor_unitario,
       factor_actualizacion,
       avaluo
)
select l.id_proceso,
       l.piso,
       l.iteracion,
       l.rol,
       l.num_linea,
       a.superficie,
       a.valor_unitario,
       a.factor_actualizacion,
       round(a.valor_unitario
           * a.superficie 
           * coalesce(l.factor_grupo_comunal, 1)
           * coalesce(l.factor_condicion, 1)
           * coalesce(l.factor_construccion_altura, 1)
           * coalesce(l.factor_corrector_comercial, 1)
           * coalesce(l.factor_depreciacion, 1)
           * coalesce(l.factor_guia_comercial, 1)
           * coalesce(l.factor_otros, 1)
       )
  from av30_opt_cca.linea_construccion lc
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = o.id_simulacion
       and a.rol = l.rol
       and a.tipo = 'CO'
       and a.num_linea = l.num_linea 
 where lc.id_proceso = %(id_proceso_optimizacion)s
   and lc.piso = %(piso)s
   and lc.iteracion = %(iteracion)s 

@print_duracion
def calcula_avaluo_lineas(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_LINEAS, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()
'''
