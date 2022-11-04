use avaluo20;

-- reav_test: prueba de reavaluo

delimiter ;
drop procedure if exists reav_test;
drop procedure if exists delete_tests;

delimiter //
create 
-- definer = jnavarro
procedure reav_test(
    -- out p_simulacion int,
    -- out p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_simulacion int;
    declare l_id_proceso int;
    declare l_tiempo datetime(3);

    set autocommit = 0;
    
    start transaction;

    set l_tiempo = current_time(3);
    
    -- completa bienes comunes si es necesario
    insert into prueba(id_proceso, rol, nombre)
    select distinct
           pr.id_proceso,
           bc.rol_bien_comun,
           case when pbc.cod_destino = 'H' then 'bien comun, habitacional' else 'bien comun, no habitacional' end as nombre
      from prueba pr
      join predio p
            on p.id_proceso = pr.id_proceso
           and p.rol = pr.rol
           and p.tiene_bien_comun = 1
      join bien_comun bc
            on bc.id_proceso = pr.id_proceso
           and bc.rol_predio = p.rol
      join predio pbc
            on pbc.id_proceso = pr.id_proceso
           and pbc.rol = bc.rol_bien_comun
      left join prueba prbc
            on prbc.id_proceso = pr.id_proceso
           and prbc.rol = bc.rol_bien_comun
     where prbc.id_proceso is null;
     
    -- completa partes si es necesario
    insert into prueba(id_proceso, rol, nombre)
    select distinct
           pr.id_proceso,
           pa.rol,
           case when pa.cod_destino = 'H' then 'parte, habitacional' else 'parte, no habitacional' end as nombre
      from prueba pr
      join predio p
            on p.id_proceso = pr.id_proceso
           and p.rol = pr.rol
           and p.tipo = 'RP'
      join predio pa
            on pa.id_proceso = pr.id_proceso
           and pa.rol_padre = pr.rol
           and pa.tipo = 'PA'
      left join prueba ppa
            on ppa.id_proceso = pr.id_proceso
           and ppa.rol = pa.rol
     where ppa.id_proceso is null;
     
    call reav_insert(get_id_catastro_prueba(), -1 /* p_id_parametros */, 1 /* test */, l_simulacion, l_id_proceso);
    
    call inicia_reinicia_tarea_en_tiempo(l_id_proceso, '0', 'reav_test', l_tiempo);
    commit;
    
    start transaction;
    call reav_procesa(l_id_proceso);
    commit;

    start transaction;
    call cierra_tarea(l_id_proceso, '0', 'reav_test');
    commit;
    
    -- set p_simulacion := l_simulacion;
    -- set p_id_proceso := l_id_proceso;
end;

create 
-- definer = jnavarro
procedure delete_tests() modifies sql data
begin
    declare l_id_proceso int;
    declare l_done int default false;
    declare l_cur_procesos cursor for
     select id
       from proceso
      where tipo = 'test'
      order by id;
    declare continue handler for not found set l_done = true;

    -- ciclo por proceso
    open l_cur_procesos;
    procesos_loop: loop
        fetch l_cur_procesos into l_id_proceso;
        if l_done then
            leave procesos_loop;
        end if;

        call delete_proceso(l_id_proceso);
    end loop;
    close l_cur_procesos;
end;
//

delimiter ;
