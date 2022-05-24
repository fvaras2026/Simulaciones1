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
    call insert_simulacion(
            p_simulacion,
            'I', -- origen: informatica
            'P', -- tipo: poblamiento
            concat('catastro simulacion ', convert(p_simulacion, char)),
            l_id_simulacion);
    insert into log(texto) values('simulacion insertada');
    commit;
    
    call insert_parametros(l_id_simulacion);
    insert into log(texto) values('parametros insertados');
    commit;

    call insert_rea_predios(l_id_simulacion);
    insert into log(texto) values('predios reavaluo insertados');
    commit;

    /*
    call insert_sim_bienes_comunes(p_id_simulacion);
    insert into log(texto) values('bienes comunes reavaluo insertados');
    commit;

    call update_sim_predios(p_id_simulacion);
    insert into log(texto) values('predios actualizados');
    commit;

    call insert_sim_lineas(p_id_simulacion);
    insert into log(texto) values('lineas insertadas');
    commit;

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

    insert into log(texto) values('simulacion cargada');
    commit;
end;
//

delimiter ;
