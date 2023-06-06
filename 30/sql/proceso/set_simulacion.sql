use avaluo30;

delimiter ;
drop procedure if exists avaluo30.set_simulacion;

delimiter //
create 
-- definer = jnavarro 
procedure set_simulacion(
    p_simulacion int,
    p_descripcion varchar(100)
)
modifies sql data
begin
    declare l_eac varchar(5);
    declare l_id_ultima_simulacion int;
    declare l_id_simulacion_eliminar int;
    
    select id,
           eac
      into l_id_ultima_simulacion,
           l_eac
      from av30_proceso.proceso
     order by id desc
     limit 1;

    select e.id
      into l_id_simulacion_eliminar
      from av30_proceso.proceso e -- eliminar
      join av30_proceso.proceso r -- renombrar
            on r.eac = l_eac
           and r.simulacion = p_simulacion
     where e.eac = l_eac
       and e.simulacion = - p_simulacion;

    if l_id_simulacion_eliminar is not null then
        call delete_proceso(l_id_simulacion_eliminar);
        commit;
    end if;

    update av30_proceso.proceso
       set simulacion = - simulacion
     where eac = l_eac
       and simulacion = p_simulacion;

    update av30_proceso.proceso
       set simulacion = p_simulacion
     where id = l_id_ultima_simulacion;

    if p_descripcion is not null then
        update av30_proceso.proceso
           set descripcion = p_descripcion
         where id = l_id_ultima_simulacion;
    end if;
end;
//

delimiter ;
