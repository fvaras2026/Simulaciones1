delimiter ;

drop procedure if exists avaluo30.simula;
drop procedure if exists avaluo30.inicia_proceso_nacional;

delimiter //

-- se invoca luego de haber creado el proceso, por lo tanto esta definido el alcance,
-- pero hay que crear los conjuntos en av30_simulacion.predio y av30_simulacion.linea,
-- y luego proceder al calculo
create 
-- definer = jnavarro
procedure avaluo30.simula(
    p_id_proceso int,
    p_print_log int
) modifies sql data
proc_label:
begin
    declare l_rol varchar(15);
    declare l_cod_comuna varchar(5);
    declare l_id_conjunto_predios int;

    select rol,
           cod_comuna,
           id_conjunto_predios 
      into l_rol,
           l_cod_comuna,
           l_id_conjunto_predios 
      from av30_proceso.proceso
     where id = p_id_proceso;

    call avaluo30.insert_coeficientes_proceso(p_id_proceso);

    if l_rol is null and l_cod_comuna is null and l_id_conjunto_predios is null then
        -- caso general, operamos a nivel nacional
        call avaluo30.inicia_proceso_nacional(p_id_proceso);
        call avaluo30.reav_procesa(p_id_proceso);
        leave proc_label;
    end if;

    if l_rol is not null then 
        call avaluo30.reav_ins_predios_rol(p_id_proceso, l_rol);
    end if;

    if l_id_conjunto_predios is not null then 
        -- completa conjunto de predios, luego inicia el proceso con el conjunto, y luego procesa
        /*
        -- por ahora dejamos de completar el conjunto, asumimos que esta correcto
        -- (en la optimizacion, completarlo antes, ver como hacerlo)
        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'completa_conjunto_predios');
        end if;
        call avaluo30.completa_conjunto_predios(l_id_conjunto_predios);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'completa_conjunto_predios');
        end if;
        */

        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'reav_ins_predios_conjunto');
        end if;
        call avaluo30.reav_ins_predios_conjunto(p_id_proceso, l_id_conjunto_predios);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'reav_ins_predios_conjunto');
        end if;
        commit;
    end if;
    
    if l_cod_comuna is not null then
        -- se procesa comuna
        call avaluo30.reav_ins_predios(p_id_proceso, l_cod_comuna, null);
    end if;

    -- insertamos lineas y procesamos
    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'reav_ins_lineas');
    end if;
    call avaluo30.reav_ins_lineas_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'reav_ins_lineas');
    end if;
    call avaluo30.reav_ins_lineas_todo(p_id_proceso);
    commit;
    call avaluo30.reav_procesa_todo(p_id_proceso, p_print_log);
    commit;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.inicia_proceso_nacional(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    start transaction;
    call avaluo30.inicia_tarea(p_id_proceso, '0', 'inicia_proceso_nacional');
    call avaluo30.completa_predios_sne(p_id_proceso);
    commit;

    open l_cur_comuna;
    predios_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave predios_loop;
        end if;

        start transaction;
        -- insert datos desde catastro
        call avaluo30.reav_ins_predios(p_id_proceso, l_cod_comuna, null);
        commit;
    end loop;
    close l_cur_comuna;
    set l_done := false;

    -- ciclo por comuna
    open l_cur_comuna;
    comuna_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        start transaction;
        -- insert datos desde catastro
        call avaluo30.reav_ins_lineas_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    call avaluo30.cierra_tarea(p_id_proceso, '0', 'inicia_proceso_nacional');
    commit;
end;
//

delimiter ;
