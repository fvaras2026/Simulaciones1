use avaluo30;

-- reav_insert: insert simulacion reavaluo

delimiter ;
drop procedure if exists avaluo30.reav_insert;

delimiter //
create 
-- definer = jnavarro
procedure reav_insert(
          p_id_catastro int,
          p_id_proceso_base int,
          p_id_parametros int,
          p_test int,
    inout p_simulacion int,
    inout p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_id_catastro int;
    declare l_procesa_roles_particulares int;
    declare l_procesa_solo_setup int;
    declare l_usa_datos_catastro int;
    declare l_cod_comuna varchar(5);
    declare l_tipo varchar(20);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_proceso, '0', 'reav_insert') then
        leave proc_label;
    end if;

    if p_simulacion is null then
        select coalesce(max(s.simulacion), 0) + 1
          into p_simulacion
          from proceso s
          join eac_operacion e
                on e.eac = s.eac
         where s.simulacion < 98;	-- TODO: parametrizar el 98!!!
    end if;

    if p_id_proceso is null then
        if p_test = 1 then
            set l_tipo := 'test';
        else
            set l_tipo := 'simulacion';
        end if;
        if p_id_catastro is null then            
            set l_id_catastro := get_id_catastro();
        end if;
        call insert_proceso(
                p_simulacion,
                coalesce(p_id_catastro, l_id_catastro),
                p_id_proceso_base,
                'A',  -- origen: Avaluaciones 
                l_tipo,
                'P',  -- tipo simulacion: poblamiento
                null, -- moneda
                concat('simulacion ', convert(p_simulacion, char)),
                p_id_proceso);
        
        commit;
    end if;
    
    call inicia_reinicia_tarea(p_id_proceso, '0', 'reav_insert');
    
    -- insert parametros (global)
    call insert_parametros_1(p_id_proceso, p_id_parametros);
    commit;

    select procesa_solo_setup,
           usa_datos_catastro
      into l_procesa_solo_setup,
           l_usa_datos_catastro
      from proceso
     where id = p_id_proceso;

    if l_procesa_solo_setup = 1 then
        leave proc_label;
    end if;

    select count(*)
      into l_procesa_roles_particulares
      from rol_proceso
     where procesar = 1;

    if p_test = 1 then
        call reav_ins_predios_test(p_id_proceso);
    elseif l_procesa_roles_particulares > 0 then
        call reav_ins_predios_particulares(p_id_proceso);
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

            if tarea_cerrada(p_id_proceso, l_cod_comuna, 'reav_insert, insert predios comuna') then
                iterate predios_loop;
            end if;

            start transaction;
            call inicia_tarea(p_id_proceso, l_cod_comuna, 'reav_insert, insert predios comuna');

            -- insert datos desde catastro
            call reav_ins_predios(p_id_proceso, l_cod_comuna);
            call cierra_tarea(p_id_proceso, l_cod_comuna, 'reav_insert, insert predios comuna');
            commit;
        end loop;
        close l_cur_comuna;
        set l_done := false;
    end if;

    -- insert parametros (global)
    call insert_parametros_2(p_id_proceso, p_id_parametros);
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

        if tarea_cerrada(p_id_proceso, l_cod_comuna, 'reav_insert, insert bienes y lineas comuna') then
            iterate comuna_loop;
        end if;

        start transaction;
        call inicia_tarea(p_id_proceso, l_cod_comuna, 'reav_insert, insert bienes y lineas comuna');

        -- insert datos desde catastro
        call reav_ins_bienes_comunes(p_id_proceso, l_cod_comuna);
        call reav_ins_lineas(        p_id_proceso, l_cod_comuna, l_usa_datos_catastro);

        call cierra_tarea(p_id_proceso, l_cod_comuna, 'reav_insert, insert bienes y lineas comuna');
        commit;
    end loop;
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'reav_insert');
    commit;
end;
//

delimiter ;
