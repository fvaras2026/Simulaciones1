delimiter ;
drop procedure if exists reset_avaluo_exento;

delimiter //
create 
-- definer = jnavarro 
procedure reset_avaluo_exento(
    p_id_simulacion int
) modifies sql data
begin
    update sim_predio
       set factor_exencion1 = 0,
           factor_exencion2 = 0,
           avaluo_exento_comuna = 0,
           avaluo_exento_partes = 0,
           avaluo_exento_habitacional = 0
     where id_simulacion = p_id_simulacion;

    commit;
end;
//

delimiter ;
