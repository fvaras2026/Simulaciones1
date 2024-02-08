drop procedure if exists av30_proceso.check_param_proceso_no_usado;
drop trigger   if exists av30_proceso.before_param_proceso_delete;
drop trigger   if exists av30_proceso.before_param_proceso_update;

delimiter //

create procedure av30_proceso.check_param_proceso_no_usado(p_id_param_proceso int) 
    begin
        declare l_found int;

        select distinct 1 
          into l_found
          from av30_proceso.proceso s
         where s.id_param_proceso = p_id_param_proceso;

        -- TODO: mejorar la indicacion de error!
        if l_found is not null then
            signal sqlstate '45000' 
               set message_text = 'parametros proceso usados, no modificable';
        end if;
    end;
//

create trigger av30_proceso.before_param_proceso_delete before delete on av30_proceso.param_proceso
    for each row call av30_proceso.check_param_proceso_no_usado(old.id);
//

create trigger av30_proceso.before_param_proceso_update before update on av30_proceso.param_proceso
    for each row call av30_proceso.check_param_proceso_no_usado(old.id);
//

delimiter ;
