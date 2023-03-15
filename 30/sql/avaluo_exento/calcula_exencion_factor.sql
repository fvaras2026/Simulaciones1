use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_factor;
drop procedure if exists avaluo30.calcula_exencion_factor_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_factor_pais(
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

        call calcula_exencion_factor(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_factor(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor');


    insert into av30_simulacion.predio_exencion_factor(
           id_proceso,
           rol,
           avaluo,
           cod_exencion1,
           ano_exencion1,
           factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           factor_exencion2)

    select s.id,
           p.rol,
           a.avaluo,
           p.cod_exencion1,
           p.ano_exencion1,
           e1.factor,
           p.cod_exencion2,
           p.ano_exencion2,
           e2.factor
      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
      left join av30_general.exencion e1 
            on e1.codigo = p.cod_exencion1
           and (p.ano_exencion1 is null or p.ano_exencion1 >= e.ano) 
      left join av30_general.exencion e2 
            on e2.codigo = p.cod_exencion2
           and (p.ano_exencion2 is null or p.ano_exencion2 >= e.ano) 
     where s.id = p_id_proceso
       and coalesce(e1.factor, e2.factor) is not null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor');   
end;
//

delimiter ;
