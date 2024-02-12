use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_comuna;
drop procedure if exists avaluo30.calcula_exencion_comuna_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_comuna_pais(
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

        call calcula_exencion_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
-- calcula avaluo exento para comuna, con tasa 0
procedure calcula_exencion_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_comuna');

    insert into av30_simulacion.predio_exencion_comuna(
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
           t.tasa_ref,
           a.avaluo * (100.0 - t.tasa_ref) / 100.0 as avaluo_exento -- = a.avaluo, dado que t.tasa_ref = 0 por condicion en el conjunto
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
      join av30_param_giro.param_tramo_tasa t
            on t.id_param_tasas = s.id_param_tasas
           and t.cod_comuna = p.cod_comuna
           and (t.cod_destino is null or t.cod_destino = p.cod_destino)
           and t.tasa_ref = 0       -- se esta calculando exencion
           and t.avaluo_desde = 0   -- solo valido para primer tramo
           and (t.avaluo_hasta is null or t.avaluo_hasta > a.avaluo)
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_comuna');   
end;
//

delimiter ;
