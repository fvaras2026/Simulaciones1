use avaluo30;

delimiter ;
drop procedure if exists avaluo30.update_valores_suelo_sim;

delimiter //

create 
-- definer = jnavarro 
procedure update_valores_suelo_sim(
    p_id_proceso int,
    p_clase varchar(5)
)
modifies sql data
begin
    update av30_param_suelo.valor_suelo d -- destino
      join av30_param_suelo.valor_suelo o -- origen
            on o.id_proceso = p_id_proceso
           and o.cod_comuna = d.cod_comuna
           and o.sector = d.sector
           and o.clase = d.clase
       set d.valor = o.valor
     where d.id_proceso = -1
       and d.clase = p_clase;
end;
//

delimiter ;
