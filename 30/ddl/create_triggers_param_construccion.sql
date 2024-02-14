drop procedure if exists av30_param_construccion.check_factor_construccion_comuna_no_usado;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_delete;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_update;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_en_grupo_delete;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_en_grupo_insert;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_en_grupo_update;
drop trigger   if exists av30_param_construccion.before_factor_construccion_grupo_comunas_delete;
drop trigger   if exists av30_param_construccion.before_factor_construccion_grupo_comunas_insert;
drop trigger   if exists av30_param_construccion.before_factor_construccion_grupo_comunas_update;

delimiter //

-- tabla factor_construccion_comuna

create procedure av30_param_construccion.check_factor_construccion_comuna_no_usado(p_id_factor_construccion_comuna int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_f_constr_comuna = p_id_factor_construccion_comuna) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_construccion.factor_construccion_comuna usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_construccion.before_factor_construccion_comuna_update 
before update on av30_param_construccion.factor_construccion_comuna
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_construccion.check_factor_construccion_comuna_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_construccion.before_factor_construccion_comuna_delete 
before delete on av30_param_construccion.factor_construccion_comuna
    for each row call av30_param_construccion.check_factor_construccion_comuna_no_usado(old.id);
//

-- tabla factor_construccion_grupo_comunas

create trigger av30_param_construccion.before_factor_construccion_grupo_comunas_insert 
before insert on av30_param_construccion.factor_construccion_grupo_comunas
    for each row call av30_param_construccion.check_factor_construccion_comuna_no_usado(new.id_factor_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_grupo_comunas_update 
before update on av30_param_construccion.factor_construccion_grupo_comunas
    for each row call av30_param_construccion.check_factor_construccion_comuna_no_usado(old.id_factor_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_grupo_comunas_delete 
before delete on av30_param_construccion.factor_construccion_grupo_comunas
    for each row call av30_param_construccion.check_factor_construccion_comuna_no_usado(old.id_factor_construccion_comuna);
//

-- tabla factor_construccion_comuna_en_grupo

create trigger av30_param_construccion.before_factor_construccion_comuna_en_grupo_insert 
before insert on av30_param_construccion.factor_construccion_comuna_en_grupo
    for each row call av30_param_construccion.check_factor_construccion_comuna_no_usado(new.id_factor_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_comuna_en_grupo_update 
before update on av30_param_construccion.factor_construccion_comuna_en_grupo
    for each row call av30_param_construccion.check_factor_construccion_comuna_no_usado(old.id_factor_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_comuna_en_grupo_delete 
before delete on av30_param_construccion.factor_construccion_comuna_en_grupo
    for each row call av30_param_construccion.check_factor_construccion_comuna_no_usado(old.id_factor_construccion_comuna);
//

delimiter ;
