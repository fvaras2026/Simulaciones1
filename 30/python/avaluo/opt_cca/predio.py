from .print_duracion import print_duracion

def procesa_predios(connection, id_proceso_optimizacion, piso, iteracion):
    calcula_avaluo_predios_lineas(connection, id_proceso_optimizacion, piso, iteracion)
    calcula_avaluo_predios_bc(connection, id_proceso_optimizacion, piso, iteracion)
    calcula_avaluo_predios_partes(connection, id_proceso_optimizacion, piso, iteracion)
    calcula_avaluo_predios(connection, id_proceso_optimizacion, piso, iteracion)

_RECALCULA_AVALUO_LINEAS = '''
insert into av30_opt_cca.predio_avaluo_lineas (
       id_proceso,
       piso,
       iteracion,
       rol,
       avaluo_terreno,
       avaluo_construccion
)
select i.id_proceso,
       i.piso,
       i.iteracion,
       p.rol,
       p.avaluo_sim_terreno,
       coalesce(sum(la.avaluo), 0) as avaluo_construccion
  from av30_opt_cca.proceso_piso_iteracion i
  join av30_opt_cca.proceso o
        on o.id = i.id_proceso
  join av30_opt_cca.predio p
        on p.id_proceso = i.id_proceso
       and p.piso = i.piso
  left join av30_opt_cca.linea_avaluo la
        on la.id_proceso = p.id_proceso
       and la.piso = p.piso
       and la.iteracion = i.iteracion
       and la.rol = p.rol
 where i.id_proceso = %(id_proceso_optimizacion)s
   and i.piso = %(piso)s
   and i.iteracion = %(iteracion)s 
 group by 1, 2, 3, 4, 5
'''

@print_duracion
def calcula_avaluo_predios_lineas(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_LINEAS, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()

_RECALCULA_AVALUO_BC = '''
insert into av30_opt_cca.predio_avaluo_bc (
       id_proceso,
       piso,
       iteracion,
       rol,
       avaluo
)
select i.id_proceso,
       i.piso,
       i.iteracion,
       p.rol,
       sum(truncate(bc.factor_prorrateo *
                    (coalesce(a.avaluo_terreno, 0) + coalesce(a.avaluo_construccion, 0)),
                    0)) as avaluo
  from av30_opt_cca.proceso_piso_iteracion i
  join av30_opt_cca.proceso o
        on o.id = i.id_proceso
  join av30_proceso.proceso s 
        on s.id = o.id_simulacion
  join av30_opt_cca.predio p
        on p.id_proceso = i.id_proceso
       and p.piso = i.piso
       and p.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
       and bc.rol_predio = p.rol 
  join av30_opt_cca.predio_avaluo_lineas a
        on a.id_proceso = p.id_proceso
       and a.iteracion = i.iteracion
       and a.rol = bc.rol_bien_comun
 where i.id_proceso = %(id_proceso_optimizacion)s
   and i.piso = %(piso)s
   and i.iteracion = %(iteracion)s 
 group by 1, 2, 3, 4
'''

@print_duracion
def calcula_avaluo_predios_bc(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_BC, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()

_RECALCULA_AVALUO_PARTES = '''
insert into av30_opt_cca.predio_avaluo_partes (
       id_proceso,
       piso,
       iteracion,
       rol,
       avaluo_terreno,
       avaluo_construccion
)
select i.id_proceso,
       i.piso,
       i.iteracion,
       p.rol,
       coalesce(sum(a.avaluo_terreno), 0) as avaluo_terreno,
       coalesce(sum(a.avaluo_construccion), 0) as avaluo_construccion
  from av30_opt_cca.proceso_piso_iteracion i
  join av30_opt_cca.proceso o
        on o.id = i.id_proceso
  join av30_proceso.proceso s 
        on s.id = o.id_simulacion
  join av30_opt_cca.predio p
        on p.id_proceso = i.id_proceso
       and p.piso = i.piso
       and p.tipo = 'RP'
  join av30_catastro.predio h
        on h.id_catastro = s.id_catastro
       and h.rol_padre = p.rol
       and h.tipo = 'PA'
  join av30_opt_cca.predio_avaluo_lineas a
        on a.id_proceso = i.id_proceso
       and a.iteracion = i.iteracion
       and a.rol = h.rol
 where i.id_proceso = %(id_proceso_optimizacion)s
   and i.piso = %(piso)s
   and i.iteracion = %(iteracion)s 
 group by 1, 2, 3, 4
'''

@print_duracion
def calcula_avaluo_predios_partes(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_PARTES, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()

_RECALCULA_AVALUO_TOTAL = '''
insert into av30_opt_cca.predio_avaluo (
       id_proceso,
       piso,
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
       i.piso,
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
       p.avaluo_muestra
  from av30_opt_cca.proceso_piso_iteracion i
  join av30_opt_cca.proceso o
        on o.id = i.id_proceso
  join av30_proceso.proceso s 
        on s.id = o.id_simulacion
  join av30_opt_cca.predio p
        on p.id_proceso = i.id_proceso
       and p.piso = i.piso
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = o.id_simulacion 
       and a.rol = p.rol
  left join av30_opt_cca.predio_avaluo_lineas avl
        on avl.id_proceso = o.id
       and avl.iteracion = i.iteracion
       and avl.rol = p.rol
  left join av30_opt_cca.predio_avaluo_bc avb
        on avb.id_proceso = o.id
       and avb.iteracion = i.iteracion
       and avb.rol = p.rol
  left join av30_opt_cca.predio_avaluo_partes avp
        on avp.id_proceso = o.id
       and avp.iteracion = i.iteracion 
       and avp.rol = p.rol
 where i.id_proceso = %(id_proceso_optimizacion)s
   and i.piso = %(piso)s
   and i.iteracion = %(iteracion)s 
'''

@print_duracion
def calcula_avaluo_predios(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_RECALCULA_AVALUO_TOTAL, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
        })
        connection.commit()
