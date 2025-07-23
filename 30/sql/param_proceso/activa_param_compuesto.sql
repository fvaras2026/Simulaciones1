delimiter ;

drop procedure if exists avaluo30.activa_param_compuesto;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.activa_param_compuesto(
    p_id int
) modifies sql data
begin
    update av30_proceso.param_compuesto a 
      join av30_proceso.param_compuesto i 
            on i.eac = a.eac 
           and i.nombre = a.nombre 
           and i.activo = 1 
       set i.activo = 0
     where a.id = p_id;      

    update av30_proceso.param_compuesto a 
       set a.activo = 1
     where a.id = p_id;      
end;
//

delimiter ;
