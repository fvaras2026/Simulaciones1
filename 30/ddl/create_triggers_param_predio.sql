drop trigger if exists av30_param_predio.before_dfl2_delete;
drop trigger if exists av30_param_predio.before_dfl2_insert;
drop trigger if exists av30_param_predio.before_dfl2_update;

drop trigger if exists av30_param_predio.before_sne_delete;
drop trigger if exists av30_param_predio.before_sne_insert;
drop trigger if exists av30_param_predio.before_sne_update;

drop trigger if exists av30_param_predio.before_ubicacion_delete;
drop trigger if exists av30_param_predio.before_ubicacion_insert;
drop trigger if exists av30_param_predio.before_ubicacion_update;
drop trigger if exists av30_param_predio.before_ubicacion_predio_delete;
drop trigger if exists av30_param_predio.before_ubicacion_predio_insert;
drop trigger if exists av30_param_predio.before_ubicacion_predio_update;

delimiter //

-- tabla dfl2

create trigger av30_param_predio.before_dfl2_insert before insert on av30_param_predio.dfl2
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_predio.before_dfl2_update before update on av30_param_predio.dfl2
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_predio.before_dfl2_delete before delete on av30_param_predio.dfl2
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla sne

create trigger av30_param_predio.before_sne_insert before insert on av30_param_predio.sne
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_predio.before_sne_update before update on av30_param_predio.sne
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_predio.before_sne_delete before delete on av30_param_predio.sne
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla ubicacion

create trigger av30_param_predio.before_ubicacion_insert before insert on av30_param_predio.ubicacion
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_predio.before_ubicacion_update before update on av30_param_predio.ubicacion
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_predio.before_ubicacion_delete before delete on av30_param_predio.ubicacion
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

delimiter ;
