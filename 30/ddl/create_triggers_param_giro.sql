drop trigger   if exists av30_param_giro.before_bam_delete;
drop trigger   if exists av30_param_giro.before_bam_insert;
drop trigger   if exists av30_param_giro.before_bam_update;

drop trigger   if exists av30_param_giro.before_sin_sobretasa_delete;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_insert;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_update;

drop trigger   if exists av30_param_giro.before_tramo_tasa_delete;
drop trigger   if exists av30_param_giro.before_tramo_tasa_insert;
drop trigger   if exists av30_param_giro.before_tramo_tasa_update;

drop procedure if exists av30_param_giro.check_tasa_no_usada;
drop trigger   if exists av30_param_giro.before_tasas_delete;
drop trigger   if exists av30_param_giro.before_tasas_insert;
drop trigger   if exists av30_param_giro.before_tasas_update;

delimiter //

-- tabla bam

create trigger av30_param_giro.before_bam_insert before insert on av30_param_giro.bam
    for each row call av30_param_giro.check_bam_no_usado(new.id_param);
//

create trigger av30_param_giro.before_bam_update before update on av30_param_giro.bam
    for each row call av30_param_giro.check_bam_no_usado(old.id_param);
//

create trigger av30_param_giro.before_bam_delete before delete on av30_param_giro.bam
    for each row call av30_param_giro.check_bam_no_usado(old.id_param);
//

-- tabla sin_sobretasa_predio

create trigger av30_param_giro.before_sin_sobretasa_insert before insert on av30_param_giro.sin_sobretasa
    for each row call av30_param_giro.check_sin_sobretasa_no_usado(new.id_param);
//

create trigger av30_param_giro.before_sin_sobretasa_update before update on av30_param_giro.sin_sobretasa
    for each row call av30_param_giro.check_sin_sobretasa_no_usado(old.id_param);
//

create trigger av30_param_giro.before_sin_sobretasa_delete before delete on av30_param_giro.sin_sobretasa
    for each row call av30_param_giro.check_sin_sobretasa_no_usado(old.id_param);
//

-- tabla tramo_tasa

create trigger av30_param_giro.before_tramo_tasa_insert before insert on av30_param_giro.tramo_tasa
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_giro.before_tramo_tasa_update before update on av30_param_giro.tramo_tasa
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_giro.before_tramo_tasa_delete before delete on av30_param_giro.tramo_tasa
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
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
