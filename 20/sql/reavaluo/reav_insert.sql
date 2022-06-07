-- reav_insert: insert simulacion reavaluo

delimiter ;
drop procedure if exists reav_insert;

delimiter //
create 
-- definer = jnavarro
procedure reav_insert(
          p_simulacion_catastro int,
    inout p_simulacion int,
    inout p_id_simulacion int
) modifies sql data
proc_label:
begin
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

    if tarea_finalizada(p_id_simulacion, '0', 'reav_insert') then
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
        call insert_simulacion(
                p_simulacion,
                p_simulacion_catastro,
                'A', -- origen: avaluaciones
                'P', -- tipo: poblamiento
                concat('simulacion ', convert(p_simulacion, char)),
                p_id_simulacion);
        insert into log(id_simulacion, texto) values(p_id_simulacion, 'simulacion insertada');
        commit;
    end if;
    
    call inicia_reinicia_tarea(p_id_simulacion, '0', 'reav_insert');
    
    -- insert parametros (global)
    call insert_parametros(p_id_simulacion);
    commit;

    -- insert predios (por comuna, pero en ciclo propio, 
    -- ya que el resto depende de predios, y los datos de catastro vienen con id cnp,
    -- en cambio los de parametro vienen con id actual, asi que es mas seguro
    -- cargar todos los predios, y luego el resto por comuna actual)
    call reav_ins_predios(p_id_simulacion);
    commit;

    -- ciclo por comuna
    open l_cur_comuna;
    comuna_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        -- insert bienes comunes y lineas
        call reav_ins_bienes_comunes(p_id_simulacion, l_cod_comuna);
        call reav_ins_lineas(        p_id_simulacion, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    call finaliza_tarea(p_id_simulacion, '0', 'reav_insert');
    commit;
end;
//

delimiter ;
