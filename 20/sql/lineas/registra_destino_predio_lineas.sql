-- Registra linea.cod_destino_predio, para visualizacion en SAS:
--    linea.cod_destino_predio = predio.cod_destino

use avaluo20;

delimiter ;
drop procedure if exists registra_destino_predio_lineas;
drop procedure if exists registra_destino_predio_lineas_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure registra_destino_predio_lineas(
    p_id_simulacion int
) modifies sql data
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
    
    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call registra_destino_predio_lineas_comuna(p_id_simulacion, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_destino_predio_lineas_comuna(
    p_id_simulacion int,
    p_cod_comuna_actual varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna_actual, 'registra_destino_predio_lineas_comuna') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_simulacion, p_cod_comuna_actual, 'registra_destino_predio_lineas_comuna');

    update linea l
      join predio p
            on p.id_simulacion = p_id_simulacion
           and p.rol = l.rol 
       set l.cod_destino_predio = p.cod_destino 
     where l.id_simulacion = p_id_simulacion
       and l.cod_comuna = p_cod_comuna_actual;

    insert into log(id_simulacion, texto) 
    values(p_id_simulacion, concat('registra_destino_predio_lineas_comuna, comuna ', p_cod_comuna_actual, ' registrada'));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna_actual, 'registra_destino_predio_lineas_comuna');
end;
//

delimiter ;
