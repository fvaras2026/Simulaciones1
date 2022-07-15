use avaluo20;

delimiter ;
drop function if exists get_id_proceso_catastro;
drop function if exists get_proceso_catastro;

delimiter //
create function get_id_proceso_catastro() returns int deterministic
begin
    declare l_id_proceso int;
    
    select max(id)
      into l_id_proceso
      from proceso
     where origen = 'C'; -- catastro

    return l_id_proceso;
end;
//

-- esto tiene sentido mientras se asocia el catastro por su simulacion en lugar de su id, como deberia ser
create function get_proceso_catastro() returns int deterministic
begin
    declare l_simulacion int;
    
    select simulacion
      into l_simulacion
      from proceso
     where origen = 'C' -- catastro
     order by id desc
     limit 1;

    return l_simulacion;
end;
//

delimiter ;
