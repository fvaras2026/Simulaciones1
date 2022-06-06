-- reavins_insert: insert reavaluo informatica

use avaluo20;

delimiter ;
drop procedure if exists reavinf_insert;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_insert(
    p_simulacion int,       -- id simulacion informatica
    out p_id_simulacion int -- id simulacion (interno)
)
modifies sql data
begin
    declare l_id_log mediumint;

    insert into log(texto) values('insert_reavaluo() iniciado');
    set l_id_log = last_insert_id();
    commit;

    call insert_simulacion(
            p_simulacion, -- simulacion.simulacion
            p_simulacion, -- simulacion.simulacion_catastro
            'I', -- origen: informatica
            'P', -- tipo: poblamiento
            concat('simulacion informatica ', convert(p_simulacion, char)),
            p_id_simulacion);
    insert into log(texto) values('simulacion insertada');
    commit;
    
    update log set id_simulacion = p_id_simulacion where id >= l_id_log;
    commit;

    call insert_parametros(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'parametros insertados');
    commit;

    call reavinf_ins_predios(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'predios reavaluo insertados');
    commit;

    call reavinf_ins_bienes_comunes(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'bienes comunes reavaluo insertados');
    commit;

    call reavinf_ins_lineas(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'lineas reavaluo insertadas');
    commit;

    /*
    call registra_rol_actual(p_id_simulacion);
    insert into log(texto) values('rol actual registrado');
    commit;
    
    call completa_info_predios(p_id_simulacion);
    insert into log(texto) values('informacion de predios actualizada');
    commit;    
    */

    call reavinf_ins_contribuciones(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'contribuciones reavaluo insertadas');
    commit;

    call registra_factores_predios(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'factores asociados a predios');
    commit;

    call calcula_factor_exencion(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'factores exencion registrados');
    commit;

    call registra_ah_predios(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'area homogenea registrada');
    commit;

    call registra_bien_comun_predios(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'bien comun principal registrado');
    commit;

    call registra_destino_predio_lineas(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'destino predio lineas registrado');
    commit;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'simulacion cargada');
    commit;
end;
//

delimiter ;
