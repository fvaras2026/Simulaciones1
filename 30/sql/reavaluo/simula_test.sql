delimiter ;

drop procedure if exists avaluo30.simula_test;

delimiter //

create procedure avaluo30.simula_test() modifies sql data
begin
    declare l_id_proceso int;

    call avaluo30.simula(
        'SNE 2025 sim 7', 
        1.23, 
        'SNE 2025, sim 7', 
        l_id_proceso);
end;
//

delimiter ;
