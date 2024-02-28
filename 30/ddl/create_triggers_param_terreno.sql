drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_insert;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_update;

drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_insert;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_update;

drop trigger   if exists av30_param_terreno.before_factor_altura_delete;
drop trigger   if exists av30_param_terreno.before_factor_altura_insert;
drop trigger   if exists av30_param_terreno.before_factor_altura_update;

drop trigger   if exists av30_param_terreno.before_factor_superficie_delete;
drop trigger   if exists av30_param_terreno.before_factor_superficie_insert;
drop trigger   if exists av30_param_terreno.before_factor_superficie_update;

drop trigger   if exists av30_param_terreno.before_valor_terreno_delete;
drop trigger   if exists av30_param_terreno.before_valor_terreno_insert;
drop trigger   if exists av30_param_terreno.before_valor_terreno_update;

delimiter //

-- tabla datos_terreno_linea

create trigger av30_param_terreno.before_datos_terreno_linea_insert 
before insert on av30_param_terreno.datos_terreno_linea
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_terreno.before_datos_terreno_linea_update 
before update on av30_param_terreno.datos_terreno_linea
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_terreno.before_datos_terreno_linea_delete 
before delete on av30_param_terreno.datos_terreno_linea
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla datos_terreno_predio

create trigger av30_param_terreno.before_datos_terreno_predio_insert 
before insert on av30_param_terreno.datos_terreno_predio
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_terreno.before_datos_terreno_predio_update 
before update on av30_param_terreno.datos_terreno_predio
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_terreno.before_datos_terreno_predio_delete 
before delete on av30_param_terreno.datos_terreno_predio
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla factor_altura

create trigger av30_param_terreno.before_factor_altura_insert 
before insert on av30_param_terreno.factor_altura
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_terreno.before_factor_altura_update 
before update on av30_param_terreno.factor_altura
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_terreno.before_factor_altura_delete 
before delete on av30_param_terreno.factor_altura
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla factor_superficie

create trigger av30_param_terreno.before_factor_superficie_insert 
before insert on av30_param_terreno.factor_superficie
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_terreno.before_factor_superficie_update 
before update on av30_param_terreno.factor_superficie
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_terreno.before_factor_superficie_delete 
before delete on av30_param_terreno.factor_superficie
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla valor_terreno
/*
create trigger av30_param_terreno.before_valor_terreno_insert 
before insert on av30_param_terreno.valor_terreno
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_terreno.before_valor_terreno_update 
before update on av30_param_terreno.valor_terreno
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_terreno.before_valor_terreno_delete 
before delete on av30_param_terreno.valor_terreno
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//
*/

delimiter ;
