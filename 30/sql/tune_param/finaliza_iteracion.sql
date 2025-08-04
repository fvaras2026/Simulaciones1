delimiter ;

drop procedure if exists avaluo30.finaliza_iteracion;

delimiter //

-- crea conjunto de predios para numero de pisos,
-- se ejecuta una vez por numero de pisos
create 
-- definer = jnavarro
procedure avaluo30.finaliza_iteracion(
    p_id_proceso int,
    out p_diferencia_valor_esperado decimal(20,4)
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
      join av30_simulacion.muestra_usada m
            on m.rol = a.rol
     where s.id = p_id_proceso;

    -- obtenemos diferencia con valor esperado
    select sum(abs(avaluo_simulacion - 0.6 * avaluo_muestra))
      into p_diferencia_valor_esperado
      from av30_simulacion.iter_tune_param_predio
     where id_proceso = p_id_proceso;

    -- registramos diferencia con valor esperado en iter_tune_param
    update av30_simulacion.iter_tune_param
       set diferencia_valor_esperado = p_diferencia_valor_esperado
     where id_proceso = p_id_proceso;

    -- limpiamos datos de procesamiento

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
end;
//

delimiter ;
