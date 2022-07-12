use avaluo20;

-- reav_test: prueba de reavaluo

delimiter ;
drop procedure if exists reav_test;

delimiter //
create 
-- definer = jnavarro
procedure reav_test(
    -- out p_simulacion int,
    -- out p_id_simulacion int
) modifies sql data
proc_label:
begin
    declare l_simulacion int;
    declare l_id_simulacion int;
    declare l_tiempo datetime(3);

    set autocommit = 0;
    
    start transaction;

    set l_tiempo = current_time(3);
    
    call reav_insert(get_simulacion_catastro(), 1 /* test */, l_simulacion, l_id_simulacion);
    
    call inicia_reinicia_tarea_en_tiempo(l_id_simulacion, '0', 'reav_test', l_tiempo);
    commit;
    
    start transaction;
    call reav_procesa(l_id_simulacion);
    commit;

    start transaction;
    call cierra_tarea(l_id_simulacion, '0', 'reav_test');
    commit;
    
    -- set p_simulacion := l_simulacion;
    -- set p_id_simulacion := l_id_simulacion;
end;
//

delimiter ;
