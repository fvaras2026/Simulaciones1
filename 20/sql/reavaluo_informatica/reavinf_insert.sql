-- reavins_insert: insert reavaluo informatica

use avaluo20;

delimiter ;
drop procedure if exists reavinf_insert;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_insert(
    p_simulacion int,       -- id simulacion informatica
    inout p_id_simulacion int -- id simulacion (interno)
)
modifies sql data
begin
    declare l_id_log mediumint;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'insert_reavaluo() iniciado');
    set l_id_log = last_insert_id();
    commit;

    if p_id_simulacion is null then
        call insert_simulacion(
                p_simulacion, -- simulacion.simulacion
                p_simulacion, -- simulacion.simulacion_catastro
                'I', -- origen: informatica
                'P', -- tipo: poblamiento
                concat('simulacion informatica ', convert(p_simulacion, char)),
                p_id_simulacion);
        insert into log(texto) values('simulacion insertada');
        set l_id_log = last_insert_id();
        update log set id_simulacion = p_id_simulacion where id >= l_id_log and id_simulacion is null;
        commit;
    end if;
    
    call inicia_reinicia_tarea(p_id_simulacion, '0', 'reavinf_insert');
    
    call insert_parametros(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'parametros insertados');
    commit;

    call reavinf_ins_predios(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'predios reavaluo insertados');
    commit;

    open l_cur_comuna;
    comuna_loop: loop        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        call reavinf_ins_bienes_comunes(p_id_simulacion, l_cod_comuna);
        call reavinf_ins_lineas(p_id_simulacion, l_cod_comuna);
        call reavinf_ins_contribuciones(p_id_simulacion, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    call completa_superficie_predios(p_id_simulacion);
    commit;

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        call registra_factores_predios_comuna(p_id_simulacion, l_cod_comuna);
        call calcula_factor_exencion_comuna(p_id_simulacion, l_cod_comuna);
        call registra_ah_predios_comuna(p_id_simulacion, l_cod_comuna);
        call registra_bien_comun_predios_comuna(p_id_simulacion, l_cod_comuna);
        call registra_destino_predio_lineas_comuna(p_id_simulacion, l_cod_comuna);
        commit;
    end loop;        
    close l_cur_comuna;

    -- simulacion informatica cargada
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'simulacion cargada');
    call finaliza_tarea(p_id_simulacion, '0', 'reavinf_insert');
    commit;
end;
//

delimiter ;
