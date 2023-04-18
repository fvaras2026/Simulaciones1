use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_partes;
drop procedure if exists avaluo30.calcula_avaluo_partes_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_partes_pais(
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

        call calcula_avaluo_partes(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_partes(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_partes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_partes');

    -- se calcula avaluo de predios compuestos
    insert into av30_simulacion.predio_avaluo_partes(
           id_proceso,
           rol,
           num_partes,
           avaluo_suelo,
           avaluo_terreno,
           avaluo_construccion)
    select s.id,
           pp.rol,
           count(*),
           sum(av.avaluo_suelo),
           sum(av.avaluo_terreno),
           sum(av.avaluo_construccion)
      from av30_proceso.proceso s
      join av30_catastro.predio pp
            on pp.id_proceso = s.id_catastro
           and pp.cod_comuna = p_cod_comuna
           and pp.tipo = 'RP' -- para evitar errores en catastro
      join av30_catastro.predio ph
            on ph.id_proceso = s.id_catastro
           and ph.rol_padre = pp.rol
           and ph.tipo = 'PA'
      join av30_simulacion.predio_avaluo_lineas av
            on av.id_proceso = s.id
           and av.rol = ph.rol
     where s.id = p_id_proceso
     group by s.id,
           pp.rol;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_partes');
end;
//

delimiter ;
