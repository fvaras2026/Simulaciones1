use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_destino;
drop procedure if exists avaluo30.calcula_exencion_destino_comuna;
drop procedure if exists avaluo30.calcula_exencion_destino_pais;
drop procedure if exists avaluo30.calcula_exencion_destino_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_destino_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_exencion_destino_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_destino_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios habitacionales') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios habitacionales');

    -- predios habitacionales en reavaluo no agricola
    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_destino,
           avaluo_exento)
    select s.id,
           p.rol,
           a.avaluo,
           'H' as cod_destino,
           least(a.avaluo, et.exencion_habitacional)
      from av30_proceso.proceso s
      join av30_simulacion.exenciones_y_tasas et 
            on et.id_proceso = s.id
           -- proceso con exencion habitacional definida
           and et.exencion_habitacional > 0
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           -- condicion para destino habitacional: tipo no es bien comun ni hijo
           and p.tipo not in ('BC', 'PA')
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
     where s.id = p_id_proceso
       -- predio con destino habitacional
       and (p.cod_destino = 'H' or (p.otro like '%H%' and a.avaluo <= et.exencion_habitacional));
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios habitacionales');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, reavaluo agricola');

    -- reavaluo agricola
    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_destino,
           avaluo_exento)
    select s.id,
           p.rol,
           a.avaluo,
           p.cod_destino,
           least(a.avaluo, et.exencion_agricola)
      from av30_proceso.proceso s
      join av30_simulacion.exenciones_y_tasas et 
            on et.id_proceso = s.id
           -- proceso con exencion agricola definida
           and et.exencion_agricola > 0
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           -- predio con destino no habitacional
           and p.cod_destino <> 'H'
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, reavaluo agricola');
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_destino_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- predios habitacionales en reavaluo no agricola
    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_destino,
           avaluo_exento)
    select s.id,
           p.rol,
           a.avaluo,
           'H' as cod_destino,
           least(a.avaluo, et.exencion_habitacional)
      from av30_proceso.proceso s
      join av30_simulacion.exenciones_y_tasas et 
            on et.id_proceso = s.id
           -- proceso con exencion habitacional definida
           and et.exencion_habitacional > 0
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           -- condicion para destino habitacional: tipo no es bien comun ni hijo
           and p.tipo not in ('BC', 'PA')
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
     where s.id = p_id_proceso
       -- predio con destino habitacional
       and (p.cod_destino = 'H' or (p.otro like '%H%' and a.avaluo <= et.exencion_habitacional));
    
    -- reavaluo agricola
    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_destino,
           avaluo_exento)
    select s.id,
           p.rol,
           a.avaluo,
           p.cod_destino,
           least(a.avaluo, et.exencion_agricola)
      from av30_proceso.proceso s
      join av30_simulacion.exenciones_y_tasas et 
            on et.id_proceso = s.id
           -- proceso con exencion agricola definida
           and et.exencion_agricola > 0
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           -- predio con destino no habitacional
           and p.cod_destino <> 'H'
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
     where s.id = p_id_proceso;
end;
//

delimiter ;
