use avaluo20;

delimiter ;
drop procedure if exists insert_reavaluo;

delimiter //
create 
-- definer = jnavarro 
procedure insert_reavaluo(
    p_simulacion int -- id simulacion informatica
)
modifies sql data
begin
    declare l_id_simulacion int;

    call avaluo20.insert_simulacion(
            p_simulacion,
            'I', -- origen: informatica
            'P', -- tipo: poblamiento
            concat('catastro simulacion ', convert(p_simulacion, char)),
            l_id_simulacion);
    insert into avaluo20.log(texto) values('simulacion insertada');
    commit;
    
    call avaluo20.insert_parametros(l_id_simulacion);
    insert into avaluo20.log(texto) values('parametros insertados');
    commit;

    call avaluo20.insert_predios_reavaluo(l_id_simulacion);
    insert into avaluo20.log(texto) values('predios reavaluo insertados');
    commit;

    call avaluo20.insert_bienes_comunes_reavaluo(l_id_simulacion);
    insert into avaluo20.log(texto) values('bienes comunes reavaluo insertados');
    commit;

    call avaluo20.insert_lineas_reavaluo(l_id_simulacion);
    insert into avaluo20.log(texto) values('lineas reavaluo insertadas');
    commit;

    /*
    call registra_rol_actual(p_id_simulacion);
    insert into log(texto) values('rol actual registrado');
    commit;
    
    call completa_info_predios(p_id_simulacion);
    insert into log(texto) values('informacion de predios actualizada');
    commit;
    
    call insert_sim_contribuciones(p_id_simulacion);
    insert into log(texto) values('contribuciones insertadas');
    commit;
    */

    insert into avaluo20.log(texto) values('simulacion cargada');
    commit;
end;
//

delimiter ;
