delimiter ;

drop procedure if exists avaluo30.crea_iter_tune;

delimiter //

-- crea registro de proceso de optimizacion
create 
-- definer = jnavarro
procedure avaluo30.crea_iter_tune(
    p_num_pisos int,
    p_id_conjunto_predios int,
    p_num_iteraciones int,
    p_optimizacion varchar(100),
    out p_id int
) modifies sql data
begin
    insert into av30_simulacion.iter_tune (
           num_pisos,
           id_conjunto_predios,
           num_iteraciones,
           optimizacion
    ) values (
           p_num_pisos,
           p_id_conjunto_predios,
           p_num_iteraciones,
           p_optimizacion
    );

    set p_id := last_insert_id();
end;
//

delimiter ;
