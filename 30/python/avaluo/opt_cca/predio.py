_RECALCULA_AVALUO_LINEAS = '''
insert into av30_opt_cca.predio_avaluo_lineas (
       id_proceso_opt_cca,
       iteracion,
       rol,
       avaluo_terreno,
       avaluo_construccion
)
select o.id,
       i.iteracion,
       p.rol,
       a.avaluo_terreno,
       coalesce(sum(la.avaluo), 0) as avaluo_construccion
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
  join av30_simulacion.predio_avaluo_lineas a
        on a.id_proceso = o.id_simulacion
       and a.rol = p.rol
  left join av30_opt_cca.linea_avaluo la
        on la.id_proceso_opt_cca = o.id
       and la.iteracion = %(iteracion)s 
       and la.rol = p.rol
 where o.id = %(id_proceso_optimizacion)s
 group by 1, 2, 3, 4
'''

_RECALCULA_AVALUO_BC = '''
insert into av30_opt_cca.predio_avaluo_bc (
       id_proceso_opt_cca,
       iteracion,
       rol,
       avaluo
)
select o.id,
       i.iteracion,
       p.rol,
       sum(truncate(bc.factor_prorrateo *
                    (coalesce(a.avaluo_terreno, 0) + coalesce(a.avaluo_construccion, 0)),
                    0)) as avaluo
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
       and p.tiene_bien_comun = 1
       and p._piso_maximo_calculado = %(piso)s
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_predio = p.rol 
  join av30_opt_cca.predio_avaluo_lineas a
        on a.id_proceso_opt_cca = o.id
       and a.iteracion = %(iteracion)s 
       and a.rol = bc.rol_bien_comun
 where o.id = %(id_proceso_optimizacion)s
 group by 1, 2, 3
'''

_RECALCULA_AVALUO_PARTES = '''
insert into av30_opt_cca.predio_avaluo_partes (
       id_proceso_opt_cca,
       iteracion,
       rol,
       avaluo_terreno,
       avaluo_construccion
)
select o.id,
       i.iteracion,
       p.rol,
       coalesce(sum(a.avaluo_terreno), 0) as avaluo_terreno,
       coalesce(sum(a.avaluo_construccion), 0) as avaluo_construccion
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
       and p.tipo = 'RP'
       and p._piso_maximo_calculado = %(piso)s
  join av30_catastro.predio h
        on h.id_catastro = p.id_catastro
       and h.rol_padre = p.rol
       and h.tipo = 'PA'
  join av30_opt_cca.predio_avaluo_lineas a
        on a.id_proceso_opt_cca = o.id
       and a.iteracion = %(iteracion)s 
       and a.rol = h.rol
 where o.id = %(id_proceso_optimizacion)s
 group by 1, 2, 3
'''

_RECALCULA_AVALUO_TOTAL = '''
insert into av30_opt_cca.predio_avaluo (
       id_proceso_opt_cca,
       iteracion,
       rol,
       avaluo_lineas_terreno,
       avaluo_lineas_construccion,
       avaluo_partes_terreno,
       avaluo_partes_construccion,
       avaluo_bienes_comunes,
       avaluo_global,
       factor_avaluo_global,
       avaluo,
       avaluo_muestra
)
select o.id id_proceso_opt_cca,
       i.iteracion,
       p.rol,
       coalesce(a.avaluo_lineas_terreno, 0),
       coalesce(avl.avaluo_construccion, 0),
       a.avaluo_partes_terreno,
       avp.avaluo_construccion,
       avb.avaluo,
       a.avaluo_global,
       a.factor_avaluo_global,
       coalesce(a.avaluo_lineas_terreno, 0)
       + coalesce(avl.avaluo_construccion, 0)
       + round(coalesce(a.avaluo_global, 0) * coalesce(a.factor_avaluo_global, 1))
       + coalesce(avb.avaluo, 0)
       + coalesce(avp.avaluo, 0),
       0 as avaluo_muestra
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
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = o.id_simulacion 
       and a.rol = p.rol
  left join av30_opt_cca.predio_avaluo_lineas avl
        on avl.id_proceso_opt_cca = o.id
       and avl.iteracion = %(iteracion)s
       and avl.rol = p.rol
  left join av30_opt_cca.predio_avaluo_bc avb
        on avb.id_proceso_opt_cca = o.id
       and avb.iteracion = %(iteracion)s
       and avb.rol = p.rol
  left join av30_opt_cca.predio_avaluo_partes avp
        on avp.id_proceso_opt_cca = o.id
       and avp.iteracion = %(iteracion)s 
       and avp.rol = p.rol
 where o.id = %(id_proceso_optimizacion)s
'''

def calcula_avaluo_predios(connection, id_proceso_optimizacion, piso, iteracion):
    # recalcula avaluo lineas
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_LINEAS, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()

    # recalcula avaluo bienes comunes
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_BC, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()

    # recalcula avaluo hijos
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_PARTES, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()


    # recalcula avaluo hijos
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_TOTAL, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()
