drop trigger   if exists av30_param_giro.before_bam_delete;
drop trigger   if exists av30_param_giro.before_bam_insert;
drop trigger   if exists av30_param_giro.before_bam_update;

drop trigger   if exists av30_param_giro.before_sin_sobretasa_delete;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_insert;
drop trigger   if exists av30_param_giro.before_sin_sobretasa_update;

drop trigger   if exists av30_param_giro.before_tramo_tasa_delete;
drop trigger   if exists av30_param_giro.before_tramo_tasa_insert;
drop trigger   if exists av30_param_giro.before_tramo_tasa_update;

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

delimiter ;
