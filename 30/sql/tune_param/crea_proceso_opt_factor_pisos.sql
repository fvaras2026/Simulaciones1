delimiter ;

drop procedure if exists avaluo30.crea_proceso_opt_factor_pisos;

delimiter //

-- crea registro de proceso de optimizacion
create 
-- definer = jnavarro
procedure avaluo30.crea_proceso_opt_factor_pisos(
    p_id_conjunto_predios int,
    p_descripcion varchar(100),
    out p_id int
) modifies sql data
begin
    insert into av30_simulacion.proceso_opt_factor_pisos (
           id_conjunto_predios,
           descripcion
    ) values (
           p_id_conjunto_predios,
           p_descripcion
    );

    set p_id := last_insert_id();
end;
//

delimiter ;
