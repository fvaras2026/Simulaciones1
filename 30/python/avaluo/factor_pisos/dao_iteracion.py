'''
procedure avaluo30.finaliza_iteracion(
    p_id_proceso int,
    out p_num_predios_avaluo_cercano int
) modifies sql data
begin
    declare l_id_param_factor_pisos int;

    -- registramos avaluos en iter_tune_param_predio
    insert into av30_simulacion.iter_tune_param_predio ( 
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
     where s.id = p_id_proceso;

    -- obtenemos diferencia con valor esperado (calculo antiguo)
    -- select sum(abs(ip.avaluo_simulacion - 0.6 * ip.avaluo_muestra))

    select count(*)
      into p_num_predios_avaluo_cercano
      from av30_proceso.proceso s
      join av30_simulacion.iter_tune_param_predio ip
            on ip.id_proceso = s.id
           and ip.avaluo_simulacion / ip.avaluo_muestra between 0.42 and 0.78
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro
           and p.rol = ip.rol
           and p.tipo in ('RI', 'RP')
     where s.id = p_id_proceso;

    -- registramos diferencia con valor esperado en iter_tune_param
    update av30_simulacion.iter_tune_param
       set num_predios_avaluo_cercano = p_num_predios_avaluo_cercano
     where id_proceso = p_id_proceso;

    -- limpiamos datos de procesamiento (esto deberia ser opcional,
    -- dirigido por un parametro de operacion)

    /*
    select s.id_param_factor_pisos
      into l_id_param_factor_pisos
      from av30_proceso.proceso s 
     where s.id = p_id_proceso;

    call avaluo30.delete_proceso_todo(p_id_proceso);
    delete from av30_proceso.proceso 
     where id = p_id_proceso;

    delete from av30_param_construccion.factor_pisos 
     where id_param = l_id_param_factor_pisos;

    delete from av30_proceso.param_compuesto
     where eac = '19'
       and nombre = 'factor_pisos'
       and id = l_id_param_factor_pisos;
    */
end;
'''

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
