use avaluo20;

delimiter ;
drop procedure if exists insert_reavaluo_inf;

delimiter //
create 
-- definer = jnavarro 
procedure insert_reavaluo_inf(
    p_simulacion int,       -- id simulacion informatica
    out p_id_simulacion int -- id simulacion (interno)
)
modifies sql data
begin
    call insert_simulacion(
            p_simulacion, -- simulacion.simulacion
            p_simulacion, -- simulacion.simulacion_catastro
            'I', -- origen: informatica
            'P', -- tipo: poblamiento
            concat('catastro simulacion ', convert(p_simulacion, char)),
            p_id_simulacion);
    insert into log(texto) values('simulacion insertada');
    commit;
    
    call insert_parametros(p_id_simulacion);
    insert into log(texto) values('parametros insertados');
    commit;

    call insert_predios_reavaluo_inf(p_id_simulacion);
    insert into log(texto) values('predios reavaluo insertados');
    commit;

    call insert_bienes_comunes_reavaluo_inf(p_id_simulacion);
    insert into log(texto) values('bienes comunes reavaluo insertados');
    commit;

    call insert_lineas_reavaluo_inf(p_id_simulacion);
    insert into log(texto) values('lineas reavaluo insertadas');
    commit;

    /*
    call registra_rol_actual(p_id_simulacion);
    insert into log(texto) values('rol actual registrado');
    commit;
    
    call completa_info_predios(p_id_simulacion);
    insert into log(texto) values('informacion de predios actualizada');
    commit;    
    */

    call insert_contribuciones_reavaluo_inf(p_id_simulacion);
    insert into log(texto) values('contribuciones reavaluo insertadas');
    commit;

    call registra_factores_predios(p_id_simulacion);
    insert into log(texto) values('factores asociados a predios');
    commit;

    call calcula_factor_exencion(p_id_simulacion);
    insert into log(texto) values('factores exencion registrados');
    commit;

    call registra_ah_predios(p_id_simulacion);
    insert into log(texto) values('area homogenea registrada');
    commit;

    call registra_bien_comun_predios(p_id_simulacion);
    insert into log(texto) values('bien comun principal registrado');
    commit;

    call registra_destino_predio_lineas(p_id_simulacion);
    insert into log(texto) values('destino predio lineas registrado');
    commit;

    insert into log(texto) values('simulacion cargada');
    commit;
end;
//

delimiter ;
