use avaluo30;

delimiter ;
drop function if exists avaluo30.get_id_catastro;
drop function if exists avaluo30.get_id_catastro_simulacion;
drop function if exists avaluo30.get_id_catastro_prueba;

delimiter //

create function get_id_catastro() returns int deterministic
begin
    declare l_id_proceso int;
    
    select max(p.id)
      into l_id_proceso
      from av30_proceso.proceso p
      join avaluo30.eac_operacion e
            on e.eac = p.eac
     where p.tipo = 'catastro';

    return l_id_proceso;
end;
//

create function get_id_catastro_prueba() returns int deterministic
begin
    declare l_id_proceso int;
    
    select min(id_proceso)
      into l_id_proceso
      from prueba;

    return l_id_proceso;
end;
//

create function get_id_catastro_simulacion(
    p_simulacion int
) returns int deterministic
begin
    declare l_id_catastro int;
    
    select id
      into l_id_catastro
      from av30_proceso.proceso
     where tipo = 'catastro'
       and simulacion = p_simulacion;

    return l_id_catastro;
end;
//

delimiter ;
