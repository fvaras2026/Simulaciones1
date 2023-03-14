use avaluo30;

delimiter ;
drop function if exists avaluo30.comuna_por_procesar;

delimiter //

create 
-- definer = jnavarro 
function comuna_por_procesar(
    p_cod_comuna varchar(5)
) returns boolean
reads sql data
begin
    declare l_count int;

    select count(*) 
      into l_count
      from av30_general.comuna_proceso
     where procesar = 1;

    if l_count = 0 then
        -- no hay filtros, todas las comunas se procesan
        return true;
    end if;
    
    select count(*) 
      into l_count
      from av30_general.comuna_proceso
     where cod_comuna = p_cod_comuna
       and procesar = 1;
    
    -- dado que hay filtros, la comuna se procesa si se encuentra en la tabla
    return l_count > 0;
end;
//

delimiter ;
