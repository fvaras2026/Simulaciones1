drop trigger   if exists av30_param_construccion.before_factor_comercial_linea_delete;
drop trigger   if exists av30_param_construccion.before_factor_comercial_linea_insert;
drop trigger   if exists av30_param_construccion.before_factor_comercial_linea_update;
drop trigger   if exists av30_param_construccion.before_factor_comercial_predio_delete;
drop trigger   if exists av30_param_construccion.before_factor_comercial_predio_insert;
drop trigger   if exists av30_param_construccion.before_factor_comercial_predio_update;

drop trigger   if exists av30_param_construccion.before_factor_grupo_comunal_delete;
drop trigger   if exists av30_param_construccion.before_factor_grupo_comunal_insert;
drop trigger   if exists av30_param_construccion.before_factor_grupo_comunal_update;
drop trigger   if exists av30_param_construccion.before_factor_construccion_delete;
drop trigger   if exists av30_param_construccion.before_factor_construccion_insert;
drop trigger   if exists av30_param_construccion.before_factor_construccion_update;
drop trigger   if exists av30_param_construccion.before_factor_construccion_grupo_comunas_delete;
drop trigger   if exists av30_param_construccion.before_factor_construccion_grupo_comunas_insert;
drop trigger   if exists av30_param_construccion.before_factor_construccion_grupo_comunas_update;
drop trigger   if exists av30_param_construccion.before_grupo_comunal_delete;
drop trigger   if exists av30_param_construccion.before_grupo_comunal_insert;
drop trigger   if exists av30_param_construccion.before_grupo_comunal_update;

drop trigger   if exists av30_param_construccion.before_factor_depreciacion_delete;
drop trigger   if exists av30_param_construccion.before_factor_depreciacion_insert;
drop trigger   if exists av30_param_construccion.before_factor_depreciacion_update;

drop trigger   if exists av30_param_construccion.before_valor_construccion_delete;
drop trigger   if exists av30_param_construccion.before_valor_construccion_insert;
drop trigger   if exists av30_param_construccion.before_valor_construccion_update;

delimiter //

-- tabla factor_comercial_linea

create trigger av30_param_construccion.before_factor_comercial_linea_insert 
before insert on av30_param_construccion.factor_comercial_linea
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_construccion.before_factor_comercial_linea_update 
before update on av30_param_construccion.factor_comercial_linea
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_construccion.before_factor_comercial_linea_delete 
before delete on av30_param_construccion.factor_comercial_linea
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla factor_comercial_predio

create trigger av30_param_construccion.before_factor_comercial_predio_insert 
before insert on av30_param_construccion.factor_comercial_predio
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_construccion.before_factor_comercial_predio_update 
before update on av30_param_construccion.factor_comercial_predio
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_construccion.before_factor_comercial_predio_delete 
before delete on av30_param_construccion.factor_comercial_predio
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla factor_construccion

create trigger av30_param_construccion.before_factor_grupo_comunal_insert 
before insert on av30_param_construccion.factor_grupo_comunal
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_construccion.before_factor_grupo_comunal_update 
before update on av30_param_construccion.factor_grupo_comunal
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_construccion.before_factor_grupo_comunal_delete 
before delete on av30_param_construccion.factor_grupo_comunal
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla factor_construccion_grupo_comunas

create trigger av30_param_construccion.before_grupo_comunal_insert 
before insert on av30_param_construccion.factor_grupo_comunal
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_construccion.before_grupo_comunal_update 
before update on av30_param_construccion.factor_grupo_comunal
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_construccion.before_grupo_comunal_delete 
before delete on av30_param_construccion.factor_grupo_comunal
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla factor_depreciacion

create trigger av30_param_construccion.before_factor_depreciacion_insert 
before insert on av30_param_construccion.factor_depreciacion
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_construccion.before_factor_depreciacion_update 
before update on av30_param_construccion.factor_depreciacion
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_construccion.before_factor_depreciacion_delete 
before delete on av30_param_construccion.factor_depreciacion
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla valor_construccion

create trigger av30_param_construccion.before_valor_construccion_insert 
before insert on av30_param_construccion.valor_construccion
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_construccion.before_valor_construccion_update 
before update on av30_param_construccion.valor_construccion
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_construccion.before_valor_construccion_delete 
before delete on av30_param_construccion.valor_construccion
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

delimiter ;
