-- reavinf_insert: insert reavaluo informatica

use avaluo20;

delimiter ;
drop procedure if exists reavinf_insert;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_insert(
    p_simulacion int,      -- id simulacion informatica
    inout p_id_proceso int -- id simulacion (interno)
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_proceso, '0', 'reav_insert') then
        leave proc_label;
    end if;

    if p_id_proceso is null then
        call insert_proceso(
                p_simulacion, -- proceso.simulacion
                get_id_catastro_simulacion(p_simulacion),
                'I',  -- origen: informatica
                'simulacion',
                'P',  -- tipo_simulacion: poblamiento
                null, -- moneda
                concat('simulacion informatica ', convert(p_simulacion, char)),
                p_id_proceso);
        commit;
    end if;
    
    call inicia_reinicia_tarea(p_id_proceso, '0', 'reavinf_insert');
    
    call insert_parametros(p_id_proceso);
    commit;

    call reavinf_ins_predios(p_id_proceso);
    commit;

    open l_cur_comuna;
    comuna_loop: loop        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop;
        end if;

        call reavinf_ins_bienes_comunes(p_id_proceso, l_cod_comuna);
        call reavinf_ins_lineas(p_id_proceso, l_cod_comuna);
        call reavinf_ins_contribuciones(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    call completa_superficie_predios(p_id_proceso);
    commit;

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop_2;
        end if;

        call registra_factores_predios_comuna(p_id_proceso, l_cod_comuna);
        call registra_factor_exencion(p_id_proceso, l_cod_comuna);
        call registra_ah_predios_comuna(p_id_proceso, l_cod_comuna);
        call registra_bien_comun_predios_comuna(p_id_proceso, l_cod_comuna);
        call registra_destino_predio_lineas_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;        
    close l_cur_comuna;

    -- simulacion informatica cargada
    call cierra_tarea(p_id_proceso, '0', 'reavinf_insert');
    commit;
end;
//

delimiter ;
