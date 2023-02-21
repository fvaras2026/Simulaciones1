use avaluo30;

-- reav_main: inserta y calcula simulacion reavaluo

delimiter ;
drop procedure if exists avaluo30.reav_main;
drop procedure if exists avaluo30.reav_main_param;
drop procedure if exists avaluo30.reav_main_sim;

delimiter //
create 
-- definer = jnavarro
procedure reav_main(
) modifies sql data
begin
    call reav_main_param(-1, -1);
end;
//

create 
-- definer = jnavarro
procedure reav_main_param(
    p_id_proceso_base int,
    p_id_parametros int
) modifies sql data
begin
    declare l_simulacion int;
    declare l_id_proceso int;
    
    call reav_main_sim(p_id_proceso_base, p_id_parametros, l_simulacion, l_id_proceso);
end;
//

create 
-- definer = jnavarro
procedure reav_main_sim(
          p_id_proceso_base int,
          p_id_parametros int, 
    inout p_simulacion int,
    inout p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_tiempo datetime(3);
    declare l_procesa_solo_setup int;

    if tarea_cerrada(p_id_proceso, '0', 'reav_main_sim') then
        leave proc_label;
    end if;

    set autocommit = 0;
    
    start transaction;

    set l_tiempo = current_time(3);
    
    if p_id_proceso is null then
        call reav_insert(get_id_catastro(), p_id_proceso_base, p_id_parametros, 0 /* test */, p_simulacion, p_id_proceso);
    end if;
    
    call inicia_reinicia_tarea_en_tiempo(p_id_proceso, '0', 'reav_main_sim', l_tiempo);
    commit;
    
    select procesa_solo_setup
      into l_procesa_solo_setup
      from proceso
     where id = p_id_proceso;

    if l_procesa_solo_setup = 0 then
        start transaction;
        call reav_procesa(p_id_proceso);
        commit;
    end if;

    start transaction;
    call cierra_tarea(p_id_proceso, '0', 'reav_main_sim');
    commit;
end;
//

delimiter ;
