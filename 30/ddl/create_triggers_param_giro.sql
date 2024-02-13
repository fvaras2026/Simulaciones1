drop procedure if exists av30_param_giro.check_param_tasas_no_usado;
drop procedure if exists av30_param_giro.check_tasa_no_usada;
drop trigger   if exists av30_param_giro.before_param_tasas_delete;
drop trigger   if exists av30_param_giro.before_param_tasas_update;
drop trigger   if exists av30_param_giro.before_param_tramo_tasa_delete;
drop trigger   if exists av30_param_giro.before_param_tramo_tasa_insert;
drop trigger   if exists av30_param_giro.before_param_tramo_tasa_update;
drop trigger   if exists av30_param_giro.before_tasas_delete;
drop trigger   if exists av30_param_giro.before_tasas_insert;
drop trigger   if exists av30_param_giro.before_tasas_update;

delimiter //

-- tabla param_tasas

create procedure av30_param_giro.check_param_tasas_no_usado(p_id_param_tasas int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_tasas = p_id_param_tasas) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_giro.param_tasas usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_giro.before_param_tasas_update before update on av30_param_giro.param_tasas
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           and old.moneda_montos = new.moneda_montos
           ) then
               call av30_param_giro.check_param_tasas_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_giro.before_param_tasas_delete before delete on av30_param_giro.param_tasas
    for each row call av30_param_giro.check_param_tasas_no_usado(old.id);
//

-- tabla param_tramo_tasa

create trigger av30_param_giro.before_param_tramo_tasa_insert before insert on av30_param_giro.param_tramo_tasa
    for each row call av30_param_giro.check_param_tasas_no_usado(new.id_param_tasas);
//

create trigger av30_param_giro.before_param_tramo_tasa_update before update on av30_param_giro.param_tramo_tasa
    for each row call av30_param_giro.check_param_tasas_no_usado(old.id_param_tasas);
//

create trigger av30_param_giro.before_param_tramo_tasa_delete before delete on av30_param_giro.param_tramo_tasa
    for each row call av30_param_giro.check_param_tasas_no_usado(old.id_param_tasas);
//

-- tabla tasas

create procedure av30_param_giro.check_tasa_no_usada(p_id_proceso int) 
    begin
        if exists(select 1 
                    from av30_simulacion.cuota_base c
                   where c.id_proceso = p_id_proceso) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_giro.tasas usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_giro.before_tasas_insert before insert on av30_param_giro.tasas
    for each row call av30_param_giro.check_tasa_no_usada(new.id_proceso);
//

create trigger av30_param_giro.before_tasas_update before update on av30_param_giro.tasas
    for each row call av30_param_giro.check_tasa_no_usada(old.id_proceso);
//

create trigger av30_param_giro.before_tasas_delete before delete on av30_param_giro.tasas
    for each row call av30_param_giro.check_tasa_no_usada(old.id_proceso);
//

delimiter ;
