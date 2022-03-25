delimiter ;
drop procedure if exists insert_simulacion;

delimiter //
create 
-- definer = jnavarro 
procedure insert_simulacion(
    p_id_simulacion int
)
modifies sql data
begin
    call inicializa_simulacion(p_id_simulacion);
    insert into log(texto) values('simulacion inicializada');
    commit;

    call insert_sim_predios(p_id_simulacion);
    insert into log(texto) values('predios insertados');
    commit;

    -- paso al interior de sim_predios
    -- call insert_sim_predios_parte(p_id_simulacion);
    -- insert into log(texto) values('predios parte insertados');
    -- commit;

    call insert_sim_bienes_comunes(p_id_simulacion);
    insert into log(texto) values('bienes comunes insertados');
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

    insert into log(texto) values('simulacion cargada');
    commit;
end;
//

delimiter ;
