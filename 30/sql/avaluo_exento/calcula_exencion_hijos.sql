use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_hijos;
drop procedure if exists avaluo30.calcula_exencion_hijos_comuna;
drop procedure if exists avaluo30.calcula_exencion_hijos_pais;
drop procedure if exists avaluo30.calcula_exencion_hijos_todo;

-- antiguos
drop procedure if exists avaluo30.calcula_exencion_partes;
drop procedure if exists avaluo30.calcula_exencion_partes_pais;
drop procedure if exists avaluo30.calcula_exencion_partes_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_hijos_pais(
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

        call calcula_exencion_hijos_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_hijos_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_hijos') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_hijos');

    insert into av30_simulacion.predio_exencion_partes(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento)

    select s.id,
           p.rol,
           sum(a.avaluo),
           sum(e.avaluo_exento)
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.tipo = 'RP'
           and p.cod_comuna = p_cod_comuna
      join av30_catastro.predio pa
            on pa.id_catastro = s.id_catastro
           and pa.tipo = 'PA'
           and pa.rol_padre = p.rol
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = pa.rol
      join av30_simulacion.predio_exencion_factor e
            on e.id_proceso = s.id
           and e.rol = pa.rol
     where s.id = p_id_proceso
     group by s.id, p.rol;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_hijos');   
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_hijos_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_simulacion.predio_exencion_partes(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento)

    select s.id,
           p.rol,
           sum(a.avaluo),
           sum(e.avaluo_exento)
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.tipo = 'RP'
      join av30_catastro.predio pa
            on pa.id_catastro = s.id_catastro
           and pa.tipo = 'PA'
           and pa.rol_padre = p.rol
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = pa.rol
      join av30_simulacion.predio_exencion_factor e
            on e.id_proceso = s.id
           and e.rol = pa.rol
     where s.id = p_id_proceso
     group by s.id, p.rol;
end;
//

delimiter ;
