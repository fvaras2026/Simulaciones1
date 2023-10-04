use avaluo30;

delimiter ;
drop procedure if exists avaluo30.set_valores_suelo_sim;

delimiter //

create 
-- definer = jnavarro 
procedure set_valores_suelo_sim(
    p_id_proceso int
)
modifies sql data
begin
    -- eliminamos valores de suelo
    delete 
      from av30_param_suelo.valor_suelo
     where id_proceso = -1;

    -- copiamos valores de suelo desde simulacion indicada
    insert into av30_param_suelo.valor_suelo(
           id_proceso,
           cod_comuna,
           sector,
           clase,
           valor)
    select -1,
           cod_comuna,
           sector,
           clase,
           valor
      from av30_param_suelo.valor_suelo
     where id_proceso = p_id_proceso;

    -- copiamos moneda desde simulacion indicada
    update av30_proceso.proceso s
      join av30_proceso.proceso p
            on p.id = p_id_proceso
       set s.moneda_terreno = p.moneda_terreno
     where s.id = -1;
end;
//

delimiter ;
