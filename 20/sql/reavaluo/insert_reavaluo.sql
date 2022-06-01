delimiter ;
drop procedure if exists insert_reavaluo;

delimiter //
create 
-- definer = jnavarro
procedure insert_reavaluo(
          p_simulacion_catastro int,
    inout p_simulacion int,
    out   p_id_simulacion int
) modifies sql data
begin
    declare l_id_log mediumint;

    insert into log(texto) values('insert_reavaluo() iniciado');
    set l_id_log = last_insert_id();
    commit;

    if p_simulacion is null then
        select coalesce(max(s.simulacion), 0) + 1
          into p_simulacion
          from simulacion s
          join eac_operacion e
                on e.eac = s.eac;
    end if;

    call insert_simulacion(
            p_simulacion,
            p_simulacion_catastro,
            'O', -- origen: avaluaciones
            'P', -- tipo: poblamiento
            concat('simulacion ', convert(p_simulacion, char)),
            p_id_simulacion);
    insert into log(texto) values('simulacion insertada');
    commit;
    
    update log set id_simulacion = p_id_simulacion where id >= l_id_log;
    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_reavaluo');
    
    call insert_parametros(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'parametros insertados');
    commit;
    
    call insert_predios_reavaluo(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'predios reavaluo insertados');
    commit;

    -- call insert_bienes_comunes_reavaluo(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'bienes comunes reavaluo insertados');
    commit;

    -- call insert_lineas_reavaluo(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'lineas reavaluo insertadas');
    commit;

    /*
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
    */

    call finaliza_tarea(p_id_simulacion, '0', 'insert_reavaluo');
    commit;
end;
//

delimiter ;
