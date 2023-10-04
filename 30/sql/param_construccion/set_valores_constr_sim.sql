use avaluo30;

delimiter ;
drop procedure if exists avaluo30.set_valores_constr_sim;

delimiter //

create 
-- definer = jnavarro 
procedure set_valores_constr_sim(
    p_id_proceso int
)
modifies sql data
begin
    -- eliminamos valores de construccion
    delete 
      from av30_param_construccion.calidad 
     where id_proceso = -1;

    -- copiamos valores de construccion desde simulacion indicada
    insert into av30_param_construccion.calidad(
           id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           valor_pesos,
           descripcion)
    select -1,
           cod_clase,
           calidad,
           valor_uf,
           valor_pesos,
           descripcion
      from av30_param_construccion.calidad
     where id_proceso = p_id_proceso;

    -- copiamos moneda desde simulacion indicada
    update av30_proceso.proceso s
      join av30_proceso.proceso p
            on p.id = p_id_proceso
       set s.moneda_construccion = p.moneda_construccion 
     where s.id = -1;
end;
//

delimiter ;
