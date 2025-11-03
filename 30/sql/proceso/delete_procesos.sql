delimiter ;
drop procedure if exists avaluo30.delete_procesos;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.delete_procesos(
      p_eac varchar(5)
) modifies sql data
begin
    declare l_id_proceso int;
    declare l_simulacion int;
    declare l_done int default false;
    declare l_cur_simulacion cursor for
     select id, simulacion
       from av30_proceso.proceso
      where eac = p_eac
        and es_final = 0
      order by simulacion;
    declare continue handler for not found set l_done = true;

    open l_cur_simulacion;
    simulacion_loop: loop        
        fetch l_cur_simulacion into l_id_proceso, l_simulacion;
        if l_done then
            leave simulacion_loop;
        end if;

        call avaluo30.delete_proceso(l_id_proceso);
        delete from av30_proceso.proceso 
         where id = l_id_proceso;
        commit;

    end loop;
    close l_cur_simulacion;
end;
//

delimiter ;
