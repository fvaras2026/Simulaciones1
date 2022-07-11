-- reav_main: inserta y calcula simulacion reavaluo

delimiter ;
drop procedure if exists reav_main;

delimiter //
create 
-- definer = jnavarro
procedure reav_main(
          p_simulacion_catastro int,  -- TODO: este parametro puede obtenerse, si es que viene null
    inout p_simulacion int,
    inout p_id_simulacion int
) modifies sql data
proc_label:
begin
    declare l_tiempo datetime(3);

    if tarea_cerrada(p_id_simulacion, '0', 'reav_main') then
        leave proc_label;
    end if;

    set autocommit = 0;
    
    start transaction;

    set l_tiempo = current_time(3);
    
    if p_id_simulacion is null then
        call reav_insert(p_simulacion_catastro, 0 /* test */, p_simulacion, p_id_simulacion);
    end if;
    
    call inicia_reinicia_tarea_en_tiempo(p_id_simulacion, '0', 'reav_main', l_tiempo);
    commit;
    
    start transaction;
    call reav_procesa(p_id_simulacion);
    commit;

    start transaction;
    call cierra_tarea(p_id_simulacion, '0', 'reav_main');
    commit;
end;
//

delimiter ;
