use avaluo30;

delimiter ;
drop procedure if exists avaluo30.set_eac_operacion;

delimiter //
create 
-- definer = jnavarro 
procedure set_eac_operacion(
    p_eac varchar(5)
)
modifies sql data
begin
    update av30_proceso.proceso
       set eac = p_eac
     where id = -1;

    update avaluo30.eac_operacion
       set eac = p_eac;
end;
//

delimiter ;
