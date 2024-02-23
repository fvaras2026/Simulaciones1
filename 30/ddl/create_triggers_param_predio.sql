drop procedure if exists av30_param_predio.check_dfl2_no_usado;
drop trigger   if exists av30_param_predio.before_dfl2_delete;
drop trigger   if exists av30_param_predio.before_dfl2_update;
drop trigger   if exists av30_param_predio.before_dfl2_predio_delete;
drop trigger   if exists av30_param_predio.before_dfl2_predio_insert;
drop trigger   if exists av30_param_predio.before_dfl2_predio_update;

drop procedure if exists av30_param_predio.check_sne_no_usado;
drop trigger   if exists av30_param_predio.before_sne_delete;
drop trigger   if exists av30_param_predio.before_sne_update;
drop trigger   if exists av30_param_predio.before_sne_predio_delete;
drop trigger   if exists av30_param_predio.before_sne_predio_insert;
drop trigger   if exists av30_param_predio.before_sne_predio_update;

drop procedure if exists av30_param_predio.check_ubicacion_no_usado;
drop trigger   if exists av30_param_predio.before_ubicacion_delete;
drop trigger   if exists av30_param_predio.before_ubicacion_update;
drop trigger   if exists av30_param_predio.before_ubicacion_predio_delete;
drop trigger   if exists av30_param_predio.before_ubicacion_predio_insert;
drop trigger   if exists av30_param_predio.before_ubicacion_predio_update;

delimiter //

-- tabla dfl2

create procedure av30_param_predio.check_dfl2_no_usado(p_id_dfl2 int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_dfl2 = p_id_dfl2) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_predio.dfl2 usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_predio.before_dfl2_update before update on av30_param_predio.dfl2
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_predio.check_dfl2_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_predio.before_dfl2_delete before delete on av30_param_predio.dfl2
    for each row call av30_param_predio.check_dfl2_no_usado(old.id);
//

-- tabla dfl2_predio

create trigger av30_param_predio.before_dfl2_predio_insert before insert on av30_param_predio.dfl2_predio
    for each row call av30_param_predio.check_dfl2_no_usado(new.id);
//

create trigger av30_param_predio.before_dfl2_predio_update before update on av30_param_predio.dfl2_predio
    for each row call av30_param_predio.check_dfl2_no_usado(old.id);
//

create trigger av30_param_predio.before_dfl2_predio_delete before delete on av30_param_predio.dfl2_predio
    for each row call av30_param_predio.check_dfl2_no_usado(old.id);
//

-- tabla sne

create procedure av30_param_predio.check_sne_no_usado(p_id_sne int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_sne = p_id_sne) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_predio.sne usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_predio.before_sne_update before update on av30_param_predio.sne
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_predio.check_sne_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_predio.before_sne_delete before delete on av30_param_predio.sne
    for each row call av30_param_predio.check_sne_no_usado(old.id);
//

-- tabla sne_predio

create trigger av30_param_predio.before_sne_predio_insert before insert on av30_param_predio.sne_predio
    for each row call av30_param_predio.check_sne_no_usado(new.id);
//

create trigger av30_param_predio.before_sne_predio_update before update on av30_param_predio.sne_predio
    for each row call av30_param_predio.check_sne_no_usado(old.id);
//

create trigger av30_param_predio.before_sne_predio_delete before delete on av30_param_predio.sne_predio
    for each row call av30_param_predio.check_sne_no_usado(old.id);
//

-- tabla ubicacion

create procedure av30_param_predio.check_ubicacion_no_usado(p_id_ubicacion int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_ubicacion = p_id_ubicacion) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_predio.ubicacion usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_predio.before_ubicacion_update before update on av30_param_predio.ubicacion
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_predio.check_ubicacion_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_predio.before_ubicacion_delete before delete on av30_param_predio.ubicacion
    for each row call av30_param_predio.check_ubicacion_no_usado(old.id);
//

-- tabla ubicacion_predio

create trigger av30_param_predio.before_ubicacion_predio_insert before insert on av30_param_predio.ubicacion_predio
    for each row call av30_param_predio.check_ubicacion_no_usado(new.id);
//

create trigger av30_param_predio.before_ubicacion_predio_update before update on av30_param_predio.ubicacion_predio
    for each row call av30_param_predio.check_ubicacion_no_usado(old.id);
//

create trigger av30_param_predio.before_ubicacion_predio_delete before delete on av30_param_predio.ubicacion_predio
    for each row call av30_param_predio.check_ubicacion_no_usado(old.id);
//

delimiter ;
