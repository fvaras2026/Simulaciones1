use avaluo30;

delimiter ;
drop function if exists avaluo30.avaluo_simulacion;
drop function if exists avaluo30.avaluo_exento_simulacion;

delimiter //
create 
-- definer = jnavarro 
function avaluo30.avaluo_simulacion(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_avaluo decimal(20,0);

    select a.avaluo
      into l_avaluo
      from av30_proceso.proceso s
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p_rol
     where s.id = p_id_proceso;

    return l_avaluo;
end;
//

create 
-- definer = jnavarro 
function avaluo30.avaluo_exento_simulacion(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_avaluo_exento decimal(20,0);

    select e.avaluo_exento
      into l_avaluo_exento
      from av30_proceso.proceso s
      join av30_simulacion.predio_avaluo_exento e
            on e.id_proceso = s.id_avaluo
           and e.rol = p_rol
     where s.id = p_id_proceso;

    return coalesce(l_avaluo_exento, 0);
end;
//

delimiter ;
