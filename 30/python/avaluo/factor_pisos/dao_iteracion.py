_SQL_REGISTRA_RESULTADOS_PREDIOS = '''
insert into av30_factor_pisos.optimizacion_param_predio ( 
       id_proceso,
       rol,
       avaluo_muestra,
       avaluo_simulacion
)
select s.id,
       a.rol,
       m.valor,
       a.avaluo / 30996.73  -- UF 01/01/2022
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
  join av30_muestras.muestra m
        on m.rol = a.rol
 where s.id = %s
'''

_SQL_SELECT_COUNT_PREDIOS_OK = '''
select count(*)
  from av30_proceso.proceso s
  join av30_factor_pisos.optimizacion_param_predio ip
        on ip.id_proceso = s.id
       and ip.avaluo_simulacion / ip.avaluo_muestra between 0.42 and 0.78
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = ip.rol
       and p.tipo in ('RI', 'RP')
 where s.id = %s
'''

_SQL_UPDATE_OPTIMIZACION_PARAM = '''
update av30_factor_pisos.optimizacion_param
   set num_predios_avaluo_ok = %(num_predios_avaluo_ok)s
 where id_proceso = %(id_proceso)s;
'''

def finaliza_iteracion(cursor, id_proceso):
    cursor.execute(_SQL_REGISTRA_RESULTADOS_PREDIOS, (id_proceso, ))

    cursor.execute(_SQL_SELECT_COUNT_PREDIOS_OK, (id_proceso, ))
    num_predios_ok = cursor.fetchone()[0]

    cursor.execute(_SQL_UPDATE_OPTIMIZACION_PARAM,
                   {
                       'id_proceso': id_proceso,
                       'num_predios_avaluo_ok': num_predios_ok
                   })

    return num_predios_ok
