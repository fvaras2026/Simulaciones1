delimiter ;

drop procedure if exists avaluo30.procesa_prueba;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.procesa_prueba(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      where codigo < '03'
      order by 1;
    declare continue handler for not found set l_done = true;

    set autocommit = 0;

    open l_cur_comuna;
    test_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave test_loop;
        end if;

        start transaction;
        call inicia_tarea(p_id_proceso, l_cod_comuna, 'probando...');
        do sleep(1);
        call cierra_tarea(p_id_proceso, l_cod_comuna, 'probando...');
        commit;
    end loop;
    close l_cur_comuna;

    call inicia_tarea(p_id_proceso, '', 'prueba finalizada');
    call cierra_tarea(p_id_proceso, '', 'prueba finalizada');
    commit;
end;
//

delimiter ;
