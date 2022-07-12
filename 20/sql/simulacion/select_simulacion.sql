use avaluo20;

delimiter ;
drop function if exists get_id_simulacion_catastro;
drop function if exists get_simulacion_catastro;

delimiter //
create function get_id_simulacion_catastro() returns int deterministic
begin
    declare l_id_simulacion int;
    
    select max(id)
      into l_id_simulacion
      from simulacion
     where origen = 'C'; -- catastro

    return l_id_simulacion;
end;
//

-- esto tiene sentido mientras se asocia el catastro por su simulacion en lugar de su id, como deberia ser
create function get_simulacion_catastro() returns int deterministic
begin
    declare l_simulacion int;
    
    select simulacion
      into l_simulacion
      from simulacion
     where origen = 'C' -- catastro
     order by id desc
     limit 1;

    return l_simulacion;
end;
//

delimiter ;
