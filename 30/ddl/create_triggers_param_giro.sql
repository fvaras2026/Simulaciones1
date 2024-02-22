drop procedure if exists av30_param_giro.check_bam_no_usado;
drop trigger   if exists av30_param_giro.before_bam_delete;
drop trigger   if exists av30_param_giro.before_bam_update;
drop trigger   if exists av30_param_giro.before_bam_predio_delete;
drop trigger   if exists av30_param_giro.before_bam_predio_insert;
drop trigger   if exists av30_param_giro.before_bam_predio_update;

drop procedure if exists av30_param_giro.check_sin_sobretasa_no_usado;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_delete;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_update;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_predio_delete;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_predio_insert;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_predio_update;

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

-- tabla bam

create procedure av30_param_giro.check_bam_no_usado(p_id_bam int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_bam = p_id_bam) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_giro.bam usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_giro.before_bam_update before update on av30_param_giro.bam
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_giro.check_bam_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_giro.before_bam_delete before delete on av30_param_giro.bam
    for each row call av30_param_giro.check_bam_no_usado(old.id);
//

-- tabla bam_predio

create trigger av30_param_giro.before_bam_predio_insert before insert on av30_param_giro.bam_predio
    for each row call av30_param_giro.check_bam_no_usado(new.id);
//

create trigger av30_param_giro.before_bam_predio_update before update on av30_param_giro.bam_predio
    for each row call av30_param_giro.check_bam_no_usado(old.id);
//

create trigger av30_param_giro.before_bam_predio_delete before delete on av30_param_giro.bam_predio
    for each row call av30_param_giro.check_bam_no_usado(old.id);
//

-- tabla sin_sobretasa

create procedure av30_param_giro.check_sin_sobretasa_no_usado(p_id_sin_sobretasa int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_sin_sobretasa = p_id_sin_sobretasa) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_giro.sin_sobretasa usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_giro.before_sin_sobretasa_update before update on av30_param_giro.sin_sobretasa
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_giro.check_sin_sobretasa_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_giro.before_sin_sobretasa_delete before delete on av30_param_giro.sin_sobretasa
    for each row call av30_param_giro.check_sin_sobretasa_no_usado(old.id);
//

-- tabla sin_sobretasa_predio

create trigger av30_param_giro.before_sin_sobretasa_predio_insert before insert on av30_param_giro.sin_sobretasa_predio
    for each row call av30_param_giro.check_sin_sobretasa_no_usado(new.id);
//

create trigger av30_param_giro.before_sin_sobretasa_predio_update before update on av30_param_giro.sin_sobretasa_predio
    for each row call av30_param_giro.check_sin_sobretasa_no_usado(old.id);
//

create trigger av30_param_giro.before_sin_sobretasa_predio_delete before delete on av30_param_giro.sin_sobretasa_predio
    for each row call av30_param_giro.check_sin_sobretasa_no_usado(old.id);
//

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
    for each row call av30_param_giro.check_param_tasas_no_usado(new.id);
//

create trigger av30_param_giro.before_param_tramo_tasa_update before update on av30_param_giro.param_tramo_tasa
    for each row call av30_param_giro.check_param_tasas_no_usado(old.id);
//

create trigger av30_param_giro.before_param_tramo_tasa_delete before delete on av30_param_giro.param_tramo_tasa
    for each row call av30_param_giro.check_param_tasas_no_usado(old.id);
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
