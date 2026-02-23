delimiter ;

drop procedure if exists avaluo30.sim_completa_conjunto_predios;
drop procedure if exists avaluo30.sim_crea_proceso_conjunto_predios;
drop procedure if exists avaluo30.sim_procesa_conjunto_predios;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.sim_procesa_conjunto_predios(
    p_id_proceso int,
    p_id_conjunto_predios int
) modifies sql data
begin
    set autocommit = 0;

    -- set proceso.id_conjunto_predios
    update av30_proceso.proceso 
       set id_conjunto_predios = p_id_conjunto_predios
     where id = p_id_proceso;

    -- conjunto a procesar
    call avaluo30.reav_ins_predios_conjunto(p_id_proceso, p_id_conjunto_predios);
    call avaluo30.reav_ins_lineas_todo(p_id_proceso);

    -- terreno
    call avaluo30.calcula_factor_superficie_funcion_todo(p_id_proceso);
    call avaluo30.calcula_factor_superficie_tramos_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_terreno_todo(p_id_proceso);

    -- calcula factores de construccion
    call avaluo30.calcula_factor_depreciacion_todo(p_id_proceso);
    call avaluo30.calcula_factor_construccion_altura_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_construccion_todo(p_id_proceso);

    -- consolida avaluo
    call avaluo30.calcula_avaluo_lineas_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_bc_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_hijos_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_total_todo(p_id_proceso);
end;
//

delimiter ;
