delimiter ;

drop procedure if exists avaluo30.finaliza_iteracion;

delimiter //

-- crea conjunto de predios para numero de pisos,
-- se ejecuta una vez por numero de pisos
create 
-- definer = jnavarro
procedure avaluo30.finaliza_iteracion(
    p_id_proceso int
) modifies sql data
begin
    declare l_id_param_factor_pisos int;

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
