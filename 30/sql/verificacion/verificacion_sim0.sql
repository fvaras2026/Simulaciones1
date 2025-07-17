delimiter ;
drop procedure if exists avaluo30.verificacion_sim0;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.verificacion_sim0(
    p_id_proceso int
) modifies sql data
begin
    call avaluo30.sim0_insert_dif_terreno(p_id_proceso);
    call avaluo30.sim0_insert_dif_construccion(p_id_proceso);
    call avaluo30.sim0_insert_dif_avaluo(p_id_proceso);
    call avaluo30.sim0_insert_dif_avaluo_exento(p_id_proceso);
    call avaluo30.sim0_set_dif_coef_terreno(p_id_proceso);
    call avaluo30.sim0_set_dif_coef_construccion(p_id_proceso);
    call avaluo30.sim0_set_dif_avaluo(p_id_proceso);
    call avaluo30.sim0_set_dif_avaluo_exento(p_id_proceso);
end;
//

delimiter ;
