-- reav_main: inserta y calcula simulacion reavaluo

delimiter ;
drop procedure if exists reav_main;

delimiter //
create 
-- definer = jnavarro
procedure reav_main(
          p_simulacion_catastro int,
    inout p_simulacion int,
    inout p_id_simulacion int
) modifies sql data
proc_label:
begin
    declare l_id_log mediumint;

    if tarea_finalizada(p_id_simulacion, '0', 'reav_main') then
        leave proc_label;
    end if;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'reav_main() iniciado');
    set l_id_log = last_insert_id();
    commit;

    call inicia_reinicia_tarea(p_id_simulacion, '0', 'reav_main');
    commit;
    
    if p_id_simulacion is null then
        call reav_insert(p_simulacion_catastro, p_simulacion, p_id_simulacion);
        update log set id_simulacion = p_id_simulacion where id >= l_id_log and id_simulacion is null;
        commit;
    end if;
    
    call reav_calcula(p_id_simulacion);
    commit;

    call finaliza_tarea(p_id_simulacion, '0', 'reav_main');
    commit;
end;
//

delimiter ;
