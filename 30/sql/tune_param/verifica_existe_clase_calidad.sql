delimiter ;
drop function if exists avaluo30.verifica_existe_clase_calidad;

delimiter //

create 
-- definer = jnavarro 
function avaluo30.verifica_existe_clase_calidad(
    p_eac varchar(5),
    p_id_conjunto_predios int,
    p_clase varchar(5),
    p_calidad int
) returns int deterministic
begin
    declare l_existe int;

    select 1
      into l_existe
     where exists(
    select 1
      from av30_simulacion.cp_predio cp
      join av30_catastro.catastro c 
            on c.eac = p_eac 
           and c.activo = 1 
      join av30_catastro.linea l 
            on l.id_catastro = c.id
           and l.rol = cp.rol
           and l.tipo_construccion = 1
           and l.cod_clase = p_clase
           and l.calidad = p_calidad
     where cp.id_conjunto_predios = p_id_conjunto_predios);

    return coalesce(l_existe, 0);
end;
//

delimiter ;
