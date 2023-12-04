use avaluo30;

delimiter ;
drop procedure if exists avaluo30.reset_ultima_simulacion;
drop procedure if exists avaluo30.set_ultima_simulacion;
drop function  if exists avaluo30.ultima_simulacion;

delimiter //
create 
-- definer = jnavarro 
procedure reset_ultima_simulacion(
)
modifies sql data
begin
    delete from ultima_simulacion;
end;
//

create 
-- definer = jnavarro 
procedure set_ultima_simulacion(
    p_simulacion int
)
modifies sql data
begin
    delete from ultima_simulacion;

    insert into ultima_simulacion(id_proceso)        
    select id
      from av30_proceso.proceso
     where simulacion = p_simulacion;
end;
//

create 
-- definer = jnavarro 
function ultima_simulacion(
) returns int deterministic
begin
    declare l_simulacion int;

    select simulacion
      into l_simulacion
      from v_ultima_simulacion;
    
    return l_simulacion;
end;
//

delimiter ;
