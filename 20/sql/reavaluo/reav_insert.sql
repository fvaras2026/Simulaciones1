-- reav_insert: insert simulacion reavaluo

delimiter ;
drop procedure if exists reav_insert;

delimiter //
create 
-- definer = jnavarro
procedure reav_insert(
          p_simulacion_catastro int,
          p_test int,
    inout p_simulacion int,
    inout p_id_simulacion int
) modifies sql data
proc_label:
begin
    declare l_simulacion_catastro int;
    declare l_cod_comuna varchar(5);
    declare l_origen varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_simulacion, '0', 'reav_insert') then
        leave proc_label;
    end if;

    if p_simulacion is null then
        select coalesce(max(s.simulacion), 0) + 1
          into p_simulacion
          from simulacion s
          join eac_operacion e
                on e.eac = s.eac;
    end if;

    if p_id_simulacion is null then
        if p_test = 1 then
            set l_origen := 'test';
        else
            set l_origen := 'A'; -- avaluaciones
        end if;
        if p_simulacion_catastro is null then            
            set l_simulacion_catastro := get_simulacion_catastro();
        end if;
        call insert_simulacion(
                p_simulacion,
                coalesce(p_simulacion_catastro, l_simulacion_catastro),
                l_origen,
                'P', -- tipo: poblamiento
                concat('simulacion ', convert(p_simulacion, char)),
                p_id_simulacion);
        
        update avaluo20.simulacion_actual set id_simulacion_20 = p_id_simulacion;
        
        commit;
    end if;
    
    call inicia_reinicia_tarea(p_id_simulacion, '0', 'reav_insert');
    
    -- insert parametros (global)
    call insert_parametros_1(p_id_simulacion);
    commit;

    if p_test = 1 then
        call reav_ins_predios_test(p_id_simulacion);
    else
        open l_cur_comuna;
        predios_loop: loop
            fetch l_cur_comuna into l_cod_comuna;
            if l_done then
                leave predios_loop;
            end if;

            if not comuna_por_procesar(l_cod_comuna) then
                iterate predios_loop;
            end if;

            if tarea_cerrada(p_id_simulacion, l_cod_comuna, 'reav_insert, insert comuna') then
                iterate predios_loop;
            end if;

            start transaction;
            call inicia_tarea(p_id_simulacion, l_cod_comuna, 'reav_insert, insert comuna');

            -- insert datos desde catastro
            call reav_ins_predios(p_id_simulacion, l_cod_comuna);
            call cierra_tarea(p_id_simulacion, l_cod_comuna, 'reav_insert, insert comuna');
            commit;
        end loop;
        close l_cur_comuna;
        set l_done := false;
    end if;

    -- insert parametros (global)
    call insert_parametros_2(p_id_simulacion);
    commit;

    -- ciclo por comuna
    open l_cur_comuna;
    comuna_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop;
        end if;

        if tarea_cerrada(p_id_simulacion, l_cod_comuna, 'reav_insert, insert comuna') then
            iterate comuna_loop;
        end if;

        start transaction;
        call inicia_tarea(p_id_simulacion, l_cod_comuna, 'reav_insert, insert comuna');

        -- insert datos desde catastro
        call reav_ins_bienes_comunes(p_id_simulacion, l_cod_comuna);
        call reav_ins_lineas(        p_id_simulacion, l_cod_comuna);

        call cierra_tarea(p_id_simulacion, l_cod_comuna, 'reav_insert, insert comuna');
        commit;
    end loop;
    close l_cur_comuna;

    call cierra_tarea(p_id_simulacion, '0', 'reav_insert');
    commit;
end;
//

delimiter ;
