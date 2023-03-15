use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_destino;
drop procedure if exists avaluo30.calcula_exencion_destino_pais;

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

        call calcula_exencion_destino(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_destino(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino');

    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_comuna,
           cod_destino,
           tasa,
           avaluo_exento)

    select s.id,
           p.rol,
           a.avaluo,
           t.cod_comuna,
           t.cod_destino,
           t.tasa,
           a.avaluo * (100.0 - t.tasa) / 100.0 as avaluo_exento
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
      join av30_param_giro.tasa t
            on t.id_proceso = s.id
           and (t.cod_destino = p.cod_destino
                -- alternativas adicionales en destino habitacional
                or (t.cod_destino = 'H' and p.otro like '%H%' and a.avaluo <= t.avaluo_hasta /* exencion_habitacional */) 
               )
           and (t.cod_comuna is null or t.cod_comuna = p.cod_comuna)
           and t.tasa = 0           -- se esta calculando exencion
           and t.avaluo_desde = 0   -- solo valido para primer tramo
           and (t.avaluo_hasta is null or t.avaluo_hasta > a.avaluo)
           and t.es_final = 1
           -- condicion adicional para destino habitacional: tipo no es bien comun ni parte
           and (t.cod_destino <> 'H' or p.tipo not in ('BC', 'PA'))
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino');   
end;
//

delimiter ;
