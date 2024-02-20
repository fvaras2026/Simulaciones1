drop procedure if exists av30_param_construccion.check_factores_comercial_no_usado;
drop trigger   if exists av30_param_construccion.before_factores_comercial_delete;
drop trigger   if exists av30_param_construccion.before_factores_comercial_update;
drop trigger   if exists av30_param_construccion.before_factor_comercial_linea_delete;
drop trigger   if exists av30_param_construccion.before_factor_comercial_linea_insert;
drop trigger   if exists av30_param_construccion.before_factor_comercial_linea_update;
drop trigger   if exists av30_param_construccion.before_factor_comercial_predio_delete;
drop trigger   if exists av30_param_construccion.before_factor_comercial_predio_insert;
drop trigger   if exists av30_param_construccion.before_factor_comercial_predio_update;

drop procedure if exists av30_param_construccion.check_factores_construccion_comuna_no_usado;
drop trigger   if exists av30_param_construccion.before_factores_construccion_comuna_delete;
drop trigger   if exists av30_param_construccion.before_factores_construccion_comuna_update;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_delete;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_insert;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_update;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_en_grupo_delete;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_en_grupo_insert;
drop trigger   if exists av30_param_construccion.before_factor_construccion_comuna_en_grupo_update;

drop procedure if exists av30_param_construccion.check_factores_depreciacion_no_usado;
drop trigger   if exists av30_param_construccion.before_factores_depreciacion_delete;
drop trigger   if exists av30_param_construccion.before_factores_depreciacion_update;
drop trigger   if exists av30_param_construccion.before_factor_depreciacion_delete;
drop trigger   if exists av30_param_construccion.before_factor_depreciacion_insert;
drop trigger   if exists av30_param_construccion.before_factor_depreciacion_update;

drop procedure if exists av30_param_construccion.check_valores_construccion_no_usado;
drop trigger   if exists av30_param_construccion.before_valores_construccion_delete;
drop trigger   if exists av30_param_construccion.before_valores_construccion_update;
drop trigger   if exists av30_param_construccion.before_valor_construccion_delete;
drop trigger   if exists av30_param_construccion.before_valor_construccion_insert;
drop trigger   if exists av30_param_construccion.before_valor_construccion_update;

delimiter //

-- tabla factores_comercial

create procedure av30_param_construccion.check_factores_comercial_no_usado(p_id_factores_comercial int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_factores_comercial = p_id_factores_comercial) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_construccion.factores_comercial usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_construccion.before_factores_comercial_update 
before update on av30_param_construccion.factores_comercial
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_construccion.check_factores_comercial_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_construccion.before_factores_comercial_delete 
before delete on av30_param_construccion.factores_comercial
    for each row call av30_param_construccion.check_factores_comercial_no_usado(old.id);
//

-- tabla factor_comercial_linea

create trigger av30_param_construccion.before_factor_comercial_linea_insert 
before insert on av30_param_construccion.factor_comercial_linea
    for each row call av30_param_construccion.check_factores_comercial_no_usado(new.id_factores_comercial);
//

create trigger av30_param_construccion.before_factor_comercial_linea_update 
before update on av30_param_construccion.factor_comercial_linea
    for each row call av30_param_construccion.check_factores_comercial_no_usado(old.id_factores_comercial);
//

create trigger av30_param_construccion.before_factor_comercial_linea_delete 
before delete on av30_param_construccion.factor_comercial_linea
    for each row call av30_param_construccion.check_factores_comercial_no_usado(old.id_factores_comercial);
//

-- tabla factor_comercial_predio

create trigger av30_param_construccion.before_factor_comercial_predio_insert 
before insert on av30_param_construccion.factor_comercial_predio
    for each row call av30_param_construccion.check_factores_comercial_no_usado(new.id_factores_comercial);
//

create trigger av30_param_construccion.before_factor_comercial_predio_update 
before update on av30_param_construccion.factor_comercial_predio
    for each row call av30_param_construccion.check_factores_comercial_no_usado(old.id_factores_comercial);
//

create trigger av30_param_construccion.before_factor_comercial_predio_delete 
before delete on av30_param_construccion.factor_comercial_predio
    for each row call av30_param_construccion.check_factores_comercial_no_usado(old.id_factores_comercial);
//

-- tabla factores_construccion_comuna

create procedure av30_param_construccion.check_factores_construccion_comuna_no_usado(p_id_factores_construccion_comuna int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_factores_constr_comuna = p_id_factores_construccion_comuna) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_construccion.factores_construccion_comuna usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_construccion.before_factores_construccion_comuna_update 
before update on av30_param_construccion.factores_construccion_comuna
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_construccion.check_factores_construccion_comuna_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_construccion.before_factores_construccion_comuna_delete 
before delete on av30_param_construccion.factores_construccion_comuna
    for each row call av30_param_construccion.check_factores_construccion_comuna_no_usado(old.id);
//

-- tabla factor_construccion_comuna

create trigger av30_param_construccion.before_factor_construccion_comuna_insert 
before insert on av30_param_construccion.factor_construccion_comuna
    for each row call av30_param_construccion.check_factores_construccion_comuna_no_usado(new.id_factores_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_comuna_update 
before update on av30_param_construccion.factor_construccion_comuna
    for each row call av30_param_construccion.check_factores_construccion_comuna_no_usado(old.id_factores_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_comuna_delete 
before delete on av30_param_construccion.factor_construccion_comuna
    for each row call av30_param_construccion.check_factores_construccion_comuna_no_usado(old.id_factores_construccion_comuna);
//

-- tabla factor_construccion_comuna_en_grupo

create trigger av30_param_construccion.before_factor_construccion_comuna_en_grupo_insert 
before insert on av30_param_construccion.factor_construccion_comuna_en_grupo
    for each row call av30_param_construccion.check_factores_construccion_comuna_no_usado(new.id_factores_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_comuna_en_grupo_update 
before update on av30_param_construccion.factor_construccion_comuna_en_grupo
    for each row call av30_param_construccion.check_factores_construccion_comuna_no_usado(old.id_factores_construccion_comuna);
//

create trigger av30_param_construccion.before_factor_construccion_comuna_en_grupo_delete 
before delete on av30_param_construccion.factor_construccion_comuna_en_grupo
    for each row call av30_param_construccion.check_factores_construccion_comuna_no_usado(old.id_factores_construccion_comuna);
//

-- tabla factores_depreciacion

create procedure av30_param_construccion.check_factores_depreciacion_no_usado(p_id_factores_depreciacion int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_factores_depreciacion = p_id_factores_depreciacion) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_construccion.factores_depreciacion usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_construccion.before_factores_depreciacion_update 
before update on av30_param_construccion.factores_depreciacion
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_construccion.check_factores_depreciacion_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_construccion.before_factores_depreciacion_delete 
before delete on av30_param_construccion.factores_depreciacion
    for each row call av30_param_construccion.check_factores_depreciacion_no_usado(old.id);
//

-- tabla factor_depreciacion

create trigger av30_param_construccion.before_factor_depreciacion_insert 
before insert on av30_param_construccion.factor_depreciacion
    for each row call av30_param_construccion.check_factores_depreciacion_no_usado(new.id_factores_depreciacion);
//

create trigger av30_param_construccion.before_factor_depreciacion_update 
before update on av30_param_construccion.factor_depreciacion
    for each row call av30_param_construccion.check_factores_depreciacion_no_usado(old.id_factores_depreciacion);
//

create trigger av30_param_construccion.before_factor_depreciacion_delete 
before delete on av30_param_construccion.factor_depreciacion
    for each row call av30_param_construccion.check_factores_depreciacion_no_usado(old.id_factores_depreciacion);
//

-- tabla valores_construccion

create procedure av30_param_construccion.check_valores_construccion_no_usado(p_id_valores_construccion int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_valores_construccion = p_id_valores_construccion) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_construccion.valores_construccion usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_construccion.before_valores_construccion_update 
before update on av30_param_construccion.valores_construccion
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           and old.tipo_moneda_montos <=> new.tipo_moneda_montos
           and old.moneda_montos <=> new.moneda_montos
           ) then
               call av30_param_construccion.check_valores_construccion_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_construccion.before_valores_construccion_delete 
before delete on av30_param_construccion.valores_construccion
    for each row call av30_param_construccion.check_valores_construccion_no_usado(old.id);
//

-- tabla valor_construccion

create trigger av30_param_construccion.before_valor_construccion_insert 
before insert on av30_param_construccion.valor_construccion
    for each row call av30_param_construccion.check_valores_construccion_no_usado(new.id_valores_construccion);
//

create trigger av30_param_construccion.before_valor_construccion_update 
before update on av30_param_construccion.valor_construccion
    for each row call av30_param_construccion.check_valores_construccion_no_usado(old.id_valores_construccion);
//

create trigger av30_param_construccion.before_valor_construccion_delete 
before delete on av30_param_construccion.valor_construccion
    for each row call av30_param_construccion.check_valores_construccion_no_usado(old.id_valores_construccion);
//

delimiter ;
