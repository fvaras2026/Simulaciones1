use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_linea;
drop procedure if exists avaluo30.calcula_exencion_linea_comuna;
drop procedure if exists avaluo30.calcula_exencion_linea_pais;
drop procedure if exists avaluo30.calcula_exencion_linea_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_linea_pais(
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

        call calcula_exencion_linea_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_linea_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_linea') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_linea');

    insert into av30_simulacion.predio_exencion_lineas(
           id_proceso,
           rol,
           tipo,
           num_linea,
           avaluo,
           cod_exencion,
           factor_exencion)
    select s.id,
           p.rol,
           l.tipo,
           l.num_linea,
           a.avaluo * coalesce(frc.factor, 1),
           l.cod_exencion,
           e.factor
      from av30_proceso.proceso s
      join av30_proceso.eac eac 
            on eac.eac = s.eac
           and eac.serie = 'A'    -- exencion a nivel de lineas solo para serie agricola
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_terreno = 1 -- exencion solo para lineas de terreno
      join av30_simulacion.linea_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
      -- join av30_general.exencion_lineas e
      join av30_param_predio.exencion e
            on e.id_param = s.id_param_exencion
           and e.tipo = 'L' 
           and e.codigo = l.cod_exencion
      left join av30_simulacion.predio_factor frc
            on frc.id_proceso = s.id
           and frc.rol = p.rol
           and frc.cod_factor = 'RECAM'
           and l.tipo_terreno = 1
     where s.id = p_id_proceso;

    insert into av30_simulacion.predio_exencion_linea(
           id_proceso,
           rol,
           avaluo_exento)
    select s.id,
           p.rol,
           sum(e.avaluo_exento)
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_exencion_lineas e
            on e.id_proceso = s.id
           and e.rol = p.rol
     where s.id = p_id_proceso
     group by s.id, 
           p.rol;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_linea');   
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_linea_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_simulacion.predio_exencion_lineas(
           id_proceso,
           rol,
           tipo,
           num_linea,
           avaluo,
           cod_exencion,
           factor_exencion)
    select s.id,
           p.rol,
           l.tipo,
           l.num_linea,
           a.avaluo * coalesce(frc.factor, 1),
           l.cod_exencion,
           e.factor
      from av30_proceso.proceso s
      join av30_proceso.eac eac 
            on eac.eac = s.eac
           and eac.serie = 'A'    -- exencion a nivel de lineas solo para serie agricola
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_terreno = 1 -- exencion solo para lineas de terreno
      join av30_simulacion.linea_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
      -- join av30_general.exencion_lineas e
      join av30_param_predio.exencion e
            on e.id_param = s.id_param_exencion
           and e.tipo = 'L' 
           and e.codigo = l.cod_exencion
      left join av30_simulacion.predio_factor frc
            on frc.id_proceso = s.id
           and frc.rol = p.rol
           and frc.cod_factor = 'RECAM'
           and l.tipo_terreno = 1
     where s.id = p_id_proceso;

    insert into av30_simulacion.predio_exencion_linea(
           id_proceso,
           rol,
           avaluo_exento)
    select s.id,
           p.rol,
           sum(e.avaluo_exento)
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_simulacion.predio_exencion_lineas e
            on e.id_proceso = s.id
           and e.rol = p.rol
     where s.id = p_id_proceso
     group by s.id, 
           p.rol;
end;
//

delimiter ;
