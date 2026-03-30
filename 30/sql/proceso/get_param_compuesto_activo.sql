delimiter ;

drop function if exists avaluo30.get_param_compuesto_activo;

delimiter //

create 
-- definer = jnavarro 
-- retorna el id del parametro compuesto activo para el eac y tipo indicados
function avaluo30.get_param_compuesto_activo(
    p_eac varchar(10),
    p_nombre varchar(50)
) returns int deterministic
reads sql data
begin
    declare l_id_param int;

    select pc.id
      into l_id_param
      from av30_proceso.param_compuesto pc
     where pc.eac = p_eac 
       and pc.nombre = p_nombre 
       and pc.activo = 1;

    return l_id_param;
end;
//

delimiter ;
