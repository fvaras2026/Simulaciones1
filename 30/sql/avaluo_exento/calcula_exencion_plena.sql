use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_plena;
drop procedure if exists avaluo30.calcula_exencion_plena_pais;
drop procedure if exists avaluo30.calcula_exencion_plenos_derechos;
drop procedure if exists avaluo30.calcula_exencion_plenos_derechos_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_plena_pais(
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

        call calcula_exencion_plena(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_plena(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_plena') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_plena');

    insert into av30_simulacion.predio_exencion_plena(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento)

    select s.id,
           p.rol,
           a.avaluo,
           a.avaluo
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
           -- TODO: ver si habria que actualizar exencion_plenos_derechos con IPC
           and a.avaluo <= coalesce(pp.exencion_plenos_derechos, s.exencion_plenos_derechos)
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_plena');   
end;
//

delimiter ;
