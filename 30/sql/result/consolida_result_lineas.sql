delimiter ;

drop procedure if exists avaluo30.consolida_result_lineas;
drop procedure if exists avaluo30.consolida_result_lineas_comuna;
drop procedure if exists avaluo30.consolida_result_lineas_pais;

delimiter //

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_lineas_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.consolida_result_lineas_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_lineas_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'consolida_result_lineas') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'consolida_result_lineas');

    call avaluo30.cierra_tarea(p_id_proceso, p_cod_comuna, 'consolida_result_lineas');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_lineas(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, '0', 'consolida_result_lineas') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, '0', 'consolida_result_lineas');

    call avaluo30.cierra_tarea(p_id_proceso, '0', 'consolida_result_lineas');
end;
//

delimiter ;
