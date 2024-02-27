drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_delete;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_insert;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_update;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_comuna_delete;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_comuna_insert;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_comuna_update;

drop trigger   if exists av30_param_suelo.before_valor_suelo_delete;
drop trigger   if exists av30_param_suelo.before_valor_suelo_insert;
drop trigger   if exists av30_param_suelo.before_valor_suelo_update;

delimiter //

-- tabla factor_distancia_camino

create trigger av30_param_suelo.before_factor_distancia_camino_insert 
before insert on av30_param_suelo.factor_distancia_camino
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_suelo.before_factor_distancia_camino_update 
before update on av30_param_suelo.factor_distancia_camino
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_suelo.before_factor_distancia_camino_delete 
before delete on av30_param_suelo.factor_distancia_camino
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla factor_distancia_camino_comuna

create trigger av30_param_suelo.before_factor_distancia_camino_comuna_insert 
before insert on av30_param_suelo.factor_distancia_camino_comuna
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_suelo.before_factor_distancia_camino_comuna_update 
before update on av30_param_suelo.factor_distancia_camino_comuna
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_suelo.before_factor_distancia_camino_comuna_delete 
before delete on av30_param_suelo.factor_distancia_camino_comuna
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla valor_suelo

create trigger av30_param_suelo.before_valor_suelo_insert 
before insert on av30_param_suelo.valor_suelo
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_param_suelo.before_valor_suelo_update 
before update on av30_param_suelo.valor_suelo
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_param_suelo.before_valor_suelo_delete 
before delete on av30_param_suelo.valor_suelo
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

delimiter ;
