delimiter ;
drop procedure if exists procesa_simulacion;
drop procedure if exists reprocesa_simulacion;
drop procedure if exists reprocesa_avaluo_exento;

delimiter //
create 
-- definer = jnavarro
procedure procesa_simulacion(
    p_eac varchar(10),
    p_origen varchar(5),
    p_tipo varchar(5), -- 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)'
    p_descripcion varchar(100),
    inout p_simulacion int,
    out p_id_simulacion int
) modifies sql data
begin
    declare l_id_log mediumint;

    insert into log(texto) values('procesa_simulacion() iniciado');
    set l_id_log = last_insert_id();
    commit;

    call crea_simulacion(p_eac, p_origen, p_tipo, p_descripcion, p_simulacion, p_id_simulacion);
    commit;
    
    call crea_salidas(p_eac, p_id_simulacion);
    commit;

    update log set id_simulacion = p_id_simulacion where id = l_id_log;
    commit;

    call registra_rol_actual(p_id_simulacion);
    commit;
    
    call modifica_clase_calidad(p_id_simulacion);
    commit;

    call calcula_avaluo_lineas_terreno(p_id_simulacion);
    commit;

    call calcula_avaluo_lineas_construccion(p_id_simulacion);
    commit;

    call calcula_avaluo_predios(p_id_simulacion);
    commit;

    call calcula_avaluo_proyectado(p_id_simulacion);
    commit;

    call calcula_factor_exencion(p_id_simulacion);
    commit;

    call calcula_avaluo_exento_anterior(p_id_simulacion);
    commit;

    call calcula_avaluo_exento(p_id_simulacion);
    commit;

    call calcula_contribuciones2(p_id_simulacion);
    commit;
    
    call completa_info_predios(p_id_simulacion);
    commit;
end;
//

create 
-- definer = jnavarro
procedure reprocesa_simulacion(
    p_eac varchar(10),
    p_id_simulacion int
    -- p_id_simulacion_comp int
) modifies sql data
begin
    call crea_salidas(p_eac, p_id_simulacion);
    commit;

    call registra_rol_actual(p_id_simulacion);
    commit;
    
    call modifica_clase_calidad(p_id_simulacion);
    commit;

    call calcula_avaluo_lineas_terreno(p_id_simulacion);
    commit;

    call calcula_avaluo_lineas_construccion(p_id_simulacion);
    commit;

    call calcula_avaluo_predios(p_id_simulacion);
    commit;

    call calcula_avaluo_proyectado(p_id_simulacion);
    commit;

    call calcula_factor_exencion(p_id_simulacion);
    commit;

    call calcula_avaluo_exento_anterior(p_id_simulacion);
    commit;
    
    call calcula_avaluo_exento(p_id_simulacion);
    commit;

    call calcula_contribuciones2(p_id_simulacion);
    commit;

    call completa_info_predios(p_id_simulacion);
    commit;

    /*
    call compara_lineas(p_id_simulacion, p_id_simulacion_comp);
    commit;

    call compara_predios(p_id_simulacion, p_id_simulacion_comp);
    commit;
    */
end;
//

create 
-- definer = jnavarro
procedure reprocesa_avaluo_exento(
    p_id_simulacion int
) modifies sql data
begin
    call calcula_avaluo_proyectado(p_id_simulacion);
    commit;

    call calcula_factor_exencion(p_id_simulacion);
    commit;

    call calcula_avaluo_exento_anterior(p_id_simulacion);
    commit;
    
    call calcula_avaluo_exento(p_id_simulacion);
    commit;
end;
//

delimiter ;

/*
prueba:
    call procesa_simulacion(
        '14',
        'A',
        'P',
        'simulacion avaluaciones',
        @simulacion,
        @id_simulacion);
*/
