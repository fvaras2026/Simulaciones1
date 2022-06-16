use avaluo20;

delimiter ;
drop procedure if exists cierra_tarea;
drop procedure if exists inicia_tarea;
drop procedure if exists inicia_tarea_en_tiempo;
drop procedure if exists inicia_reinicia_tarea;
drop procedure if exists inicia_reinicia_tarea_en_tiempo;
drop function if exists tarea_abierta;
drop function if exists tarea_cerrada;

delimiter //

create 
-- definer = jnavarro 
procedure inicia_tarea(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_tarea varchar(100)
)
modifies sql data
begin
    call inicia_tarea_en_tiempo(p_id_simulacion, p_cod_comuna, p_tarea, current_time(3));
end;
//

create 
-- definer = jnavarro 
procedure inicia_tarea_en_tiempo(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_tarea varchar(100),
    p_tiempo datetime(3)
)
modifies sql data
begin
    declare l_count int;

    select count(*) 
      into l_count
      from tarea 
     where id_simulacion = p_id_simulacion
       and cod_comuna = p_cod_comuna 
       and tarea = p_tarea
       and fin is null;

    if l_count = 0 then
        insert into tarea(id_simulacion, cod_comuna, tarea, inicio) 
        values(p_id_simulacion, p_cod_comuna, p_tarea, p_tiempo);
    end if;
end;
//

create 
-- definer = jnavarro 
procedure inicia_reinicia_tarea_en_tiempo(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_tarea varchar(100),
    p_tiempo datetime(3)
)
modifies sql data
begin
    declare l_count int;

    select count(*) 
      into l_count
      from tarea 
     where id_simulacion = p_id_simulacion
       and cod_comuna = p_cod_comuna 
       and tarea = p_tarea;

    if l_count = 0 then
        insert into tarea(id_simulacion, cod_comuna, tarea, inicio) 
        values(p_id_simulacion, p_cod_comuna, p_tarea, p_tiempo);
    end if;
end;
//

create 
-- definer = jnavarro 
procedure inicia_reinicia_tarea(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_tarea varchar(100)
)
modifies sql data
begin
    call inicia_reinicia_tarea_en_tiempo(p_id_simulacion, p_cod_comuna, p_tarea, current_time(3));
end;
//

create 
-- definer = jnavarro 
procedure cierra_tarea(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_tarea varchar(100)
)
modifies sql data
begin
    update tarea
       set fin = current_time(3)
     where id_simulacion = p_id_simulacion
       and cod_comuna = p_cod_comuna 
       and tarea = p_tarea;
end;
//

create 
-- definer = jnavarro 
function tarea_abierta(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_tarea varchar(100)
) returns boolean
reads sql data
begin
    declare l_count int;

    select count(*) 
      into l_count
      from tarea 
     where id_simulacion = p_id_simulacion
       and cod_comuna = p_cod_comuna 
       and tarea = p_tarea
       and fin is null;

    return l_count = 1;
end;
//

create 
-- definer = jnavarro 
function tarea_cerrada(
    p_id_simulacion int,
    p_cod_comuna varchar(5),
    p_tarea varchar(100)
) returns boolean
reads sql data
begin
    declare l_count int;

    select count(*) 
      into l_count
      from tarea 
     where id_simulacion = p_id_simulacion
       and cod_comuna = p_cod_comuna 
       and tarea = p_tarea
       and fin is not null;

    return l_count = 1;
end;
//

delimiter ;
