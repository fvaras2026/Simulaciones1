delimiter ;

drop procedure if exists avaluo30.detiene_proceso_si_req;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.detiene_proceso_si_req(
    p_id_proceso int
) modifies sql data
begin
    declare l_detencion int;

    select p.ind_detencion
      into l_detencion
      from av30_proceso.proceso p
     where p.id = p_id_proceso;

    if l_detencion > 1 then
        signal sqlstate '45001' 
           set message_text = 'proceso detenido';
    end if;
end;
//

delimiter ;
