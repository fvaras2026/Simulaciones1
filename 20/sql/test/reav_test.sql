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
    -- out p_id_simulacion int
) modifies sql data
proc_label:
begin
    declare l_simulacion int;
    declare l_id_simulacion int;
    declare l_tiempo datetime(3);

    set autocommit = 0;
    
    start transaction;

    set l_tiempo = current_time(3);
    
    -- completa bienes comunes si es necesario
    insert into prueba(id_simulacion, rol, nombre)
    select distinct
           pr.id_simulacion,
           bc.rol_bien_comun,
           case when pbc.cod_destino = 'H' then 'bien comun, habitacional' else 'bien comun, no habitacional' end as nombre
      from prueba pr
      join predio p
            on p.id_simulacion = pr.id_simulacion
           and p.rol = pr.rol
           and p.tiene_bien_comun = 1
      join bien_comun bc
            on bc.id_simulacion = pr.id_simulacion
           and bc.rol_predio = p.rol
      join predio pbc
            on pbc.id_simulacion = pr.id_simulacion
           and pbc.rol = bc.rol_bien_comun
      left join prueba prbc
            on prbc.id_simulacion = pr.id_simulacion
           and prbc.rol = bc.rol_bien_comun
     where prbc.id_simulacion is null;
     
    -- completa partes si es necesario
    insert into prueba(id_simulacion, rol, nombre)
    select distinct
           pr.id_simulacion,
           pa.rol,
           case when pa.cod_destino = 'H' then 'parte, habitacional' else 'parte, no habitacional' end as nombre
      from prueba pr
      join predio p
            on p.id_simulacion = pr.id_simulacion
           and p.rol = pr.rol
           and p.tipo = 'RP'
      join predio pa
            on pa.id_simulacion = pr.id_simulacion
           and pa.rol_padre = pr.rol
           and pa.tipo = 'PA'
      left join prueba ppa
            on ppa.id_simulacion = pr.id_simulacion
           and ppa.rol = pa.rol
     where ppa.id_simulacion is null;
     
    call reav_insert(get_simulacion_catastro(), 1 /* test */, l_simulacion, l_id_simulacion);
    
    call inicia_reinicia_tarea_en_tiempo(l_id_simulacion, '0', 'reav_test', l_tiempo);
    commit;
    
    start transaction;
    call reav_procesa(l_id_simulacion);
    commit;

    start transaction;
    call cierra_tarea(l_id_simulacion, '0', 'reav_test');
    commit;
    
    -- set p_simulacion := l_simulacion;
    -- set p_id_simulacion := l_id_simulacion;
end;

create 
-- definer = jnavarro
procedure delete_tests() modifies sql data
begin
    declare l_id_simulacion int;
    declare l_done int default false;
    declare l_cur_simulaciones cursor for
     select id
       from simulacion
      where origen = 'test'
      order by id;
    declare continue handler for not found set l_done = true;

    -- ciclo por comuna
    open l_cur_simulaciones;
    simulaciones_loop: loop
        fetch l_cur_simulaciones into l_id_simulacion;
        if l_done then
            leave simulaciones_loop;
        end if;

        call delete_simulacion(l_id_simulacion);
    end loop;
    close l_cur_simulaciones;
end;
//

delimiter ;
