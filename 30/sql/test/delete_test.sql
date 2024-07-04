delimiter ;
drop procedure if exists avaluo30.delete_test;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.delete_test(
    p_id_proceso int
) modifies sql data
begin
    declare l_tipo varchar(100);

    select tipo
      into l_tipo
      from av30_proceso.proceso
     where id = p_id_proceso;
    
    if l_tipo <> 'test' then
        signal sqlstate '45000' 
           set message_text = 'proceso no es un test';
    end if;

    call delete_proceso(p_id_proceso);
    delete 
      from av30_proceso.proceso
     where id = p_id_proceso;

    commit;
end;
//

delimiter ;
