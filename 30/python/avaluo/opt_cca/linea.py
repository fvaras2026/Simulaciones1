_RECALCULA_LINEA_CONSTRUCCION = '''
insert into av30_opt_cca.linea_construccion (
       id_proceso_opt_cca,
       iteracion,
       rol,
       num_linea,
       factor_grupo_comunal,
       factor_condicion,
       factor_corrector_comercial,
       factor_depreciacion,
       factor_guia_comercial,
       factor_otros,
       factor_construccion_altura,
       valor_unitario
)
select o.id,
       i.iteracion,
       p.rol,
       lc.num_linea,
       lc.factor_grupo_comunal,
       lc.factor_condicion,
       lc.factor_corrector_comercial,
       lc.factor_depreciacion,
       lc.factor_guia_comercial,
       lc.factor_otros,
       i.factor_construccion_altura,
       lc.valor_unitario
  from av30_opt_cca.proceso_opt_cca o
  join av30_opt_cca.opt_piso_iteracion i
        on i.id_proceso_opt_cca = o.id
       and i.piso = %(piso)s
       and i.iteracion = %(iteracion)s 
  join av30_simulacion.cp_conjunto_predios ccp
        on ccp.id = o.id_conjunto_predios
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = ccp.id
  join av30_catastro.predio p
        on p.id_catastro = ccp.id_catastro
       and p.rol = cp.rol
       and p._piso_maximo_calculado = %(piso)s
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = o.id_simulacion
       and lc.rol = p.rol 
 where o.id = %(id_proceso_optimizacion)s
'''

_RECALCULA_AVALUO_LINEAS = '''
insert into av30_opt_cca.linea_avaluo (
       id_proceso_opt_cca,
       iteracion,
       rol,
       num_linea,
       superficie,
       valor_unitario,
       factor_actualizacion,
       avaluo
)
select o.id,
       i.iteracion,
       p.rol,
       lc.num_linea,
       a.superficie,
       a.valor_unitario,
       a.factor_actualizacion,
       round(a.valor_unitario
           * a.superficie 
           * coalesce(lco.factor_grupo_comunal, 1)
           * coalesce(lco.factor_condicion, 1)
           * coalesce(lco.factor_construccion_altura, 1)
           * coalesce(lco.factor_corrector_comercial, 1)
           * coalesce(lco.factor_depreciacion, 1)
           * coalesce(lco.factor_guia_comercial, 1)
           * coalesce(lco.factor_otros, 1)
       )
  from av30_opt_cca.proceso_opt_cca o
  join av30_opt_cca.opt_piso_iteracion i
        on i.id_proceso_opt_cca = o.id
       and i.piso = %(piso)s
       and i.iteracion = %(iteracion)s 
  join av30_simulacion.cp_conjunto_predios ccp
        on ccp.id = o.id_conjunto_predios
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = ccp.id
  join av30_catastro.predio p
        on p.id_catastro = ccp.id_catastro
       and p.rol = cp.rol
       and p._piso_maximo_calculado = %(piso)s
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = o.id_simulacion
       and lc.rol = p.rol 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = o.id_simulacion
       and a.rol = p.rol
       and a.tipo_construccion = 1
       and a.num_linea = lc.num_linea
  join av30_opt_cca.linea_construccion lco
        on lco.id_proceso_opt_cca = o.id
       and lco.iteracion = %(iteracion)s 
       and lco.rol = p.rol
       and lco.num_linea = lc.num_linea
 where o.id = %(id_proceso_optimizacion)s
'''

def calcula_avaluo_lineas(connection, id_proceso_optimizacion, piso, iteracion):
    # recalcula linea_construccion
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_LINEA_CONSTRUCCION, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()

        cursor.execute(_RECALCULA_AVALUO_LINEAS, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()
