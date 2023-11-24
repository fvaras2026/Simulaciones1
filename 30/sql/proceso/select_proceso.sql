use avaluo30;

delimiter ;
drop function if exists avaluo30.get_id_catastro;
drop function if exists avaluo30.get_id_catastro_simulacion;
drop function if exists avaluo30.get_id_catastro_prueba;

delimiter //

-- obtiene el catastro que le corresponde a la simulacion indicada
create function get_id_catastro(
) returns int deterministic
begin
    declare l_id_proceso int;

    -- obtenemos el id del catastro de simulacion maxima,
    -- correspondiente al EAC en operacion
    select c.id
      from avaluo30.eac_operacion o
      join av30_proceso.eac eac_s
            on eac_s.eac = o.eac
      join av30_proceso.proceso c
            on c.tipo = 'catastro'
      join av30_proceso.eac eac_c
            on eac_c.serie = eac_s.serie
           and coalesce(eac_c.detalle, '') = coalesce(eac_s.detalle)
           -- se comenta la linea siguiente,
           -- para soportar EACs diferentes, compatibles
           -- (misma serie, mismo detalle)
           -- and eac_c.eac = c.eac
     order by c.simulacion desc
     limit 1;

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

-- obtiene el catastro asociado a la simulacion indicada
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
