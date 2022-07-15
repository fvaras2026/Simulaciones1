-- reav_main: inserta y calcula simulacion reavaluo

delimiter ;
drop procedure if exists reav_main;

delimiter //
create 
-- definer = jnavarro
procedure reav_main(
    inout p_simulacion int,
    inout p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_tiempo datetime(3);

    if tarea_cerrada(p_id_proceso, '0', 'reav_main') then
        leave proc_label;
    end if;

    set autocommit = 0;
    
    start transaction;

    set l_tiempo = current_time(3);
    
    if p_id_proceso is null then
        call reav_insert(get_proceso_catastro(), 0 /* test */, p_simulacion, p_id_proceso);
    end if;
    
    call inicia_reinicia_tarea_en_tiempo(p_id_proceso, '0', 'reav_main', l_tiempo);
    commit;
    
    start transaction;
    call reav_procesa(p_id_proceso);
    commit;

    start transaction;
    call cierra_tarea(p_id_proceso, '0', 'reav_main');
    commit;
end;
//

delimiter ;
