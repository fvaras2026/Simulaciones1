drop procedure if exists av30_param_suelo.check_factores_distancia_camino_no_usado;
drop trigger   if exists av30_param_suelo.before_factores_distancia_camino_delete;
drop trigger   if exists av30_param_suelo.before_factores_distancia_camino_update;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_delete;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_insert;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_update;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_comuna_delete;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_comuna_insert;
drop trigger   if exists av30_param_suelo.before_factor_distancia_camino_comuna_update;

drop procedure if exists av30_param_suelo.check_valores_suelo_no_usado;
drop trigger   if exists av30_param_suelo.before_valores_suelo_delete;
drop trigger   if exists av30_param_suelo.before_valores_suelo_update;
drop trigger   if exists av30_param_suelo.before_valor_suelo_delete;
drop trigger   if exists av30_param_suelo.before_valor_suelo_insert;
drop trigger   if exists av30_param_suelo.before_valor_suelo_update;

delimiter //

-- tabla factores_distancia_camino

create procedure av30_param_suelo.check_factores_distancia_camino_no_usado(p_id_factores_distancia_camino int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_factores_distancia_camino = p_id_factores_distancia_camino) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_suelo.factores_distancia_camino usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_suelo.before_factores_distancia_camino_update 
before update on av30_param_suelo.factores_distancia_camino
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           and old.id_ref <=> new.id_ref
           ) then
               call av30_param_suelo.check_factores_distancia_camino_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_suelo.before_factores_distancia_camino_delete 
before delete on av30_param_suelo.factores_distancia_camino
    for each row call av30_param_suelo.check_factores_distancia_camino_no_usado(old.id);
//

-- tabla factor_distancia_camino

create trigger av30_param_suelo.before_factor_distancia_camino_insert 
before insert on av30_param_suelo.factor_distancia_camino
    for each row call av30_param_suelo.check_factores_distancia_camino_no_usado(new.id_factores_distancia_camino);
//

create trigger av30_param_suelo.before_factor_distancia_camino_update 
before update on av30_param_suelo.factor_distancia_camino
    for each row call av30_param_suelo.check_factores_distancia_camino_no_usado(old.id_factores_distancia_camino);
//

create trigger av30_param_suelo.before_factor_distancia_camino_delete 
before delete on av30_param_suelo.factor_distancia_camino
    for each row call av30_param_suelo.check_factores_distancia_camino_no_usado(old.id_factores_distancia_camino);
//

-- tabla factor_distancia_camino_comuna

create trigger av30_param_suelo.before_factor_distancia_camino_comuna_insert 
before insert on av30_param_suelo.factor_distancia_camino_comuna
    for each row call av30_param_suelo.check_factores_distancia_camino_no_usado(new.id_factores_distancia_camino);
//

create trigger av30_param_suelo.before_factor_distancia_camino_comuna_update 
before update on av30_param_suelo.factor_distancia_camino_comuna
    for each row call av30_param_suelo.check_factores_distancia_camino_no_usado(old.id_factores_distancia_camino);
//

create trigger av30_param_suelo.before_factor_distancia_camino_comuna_delete 
before delete on av30_param_suelo.factor_distancia_camino_comuna
    for each row call av30_param_suelo.check_factores_distancia_camino_no_usado(old.id_factores_distancia_camino);
//

-- tabla valores_suelo

create procedure av30_param_suelo.check_valores_suelo_no_usado(p_id_valores_suelo int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_valores_suelo = p_id_valores_suelo) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_suelo.valores_suelo usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_suelo.before_valores_suelo_update 
before update on av30_param_suelo.valores_suelo
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           and old.tipo_moneda_montos <=> new.tipo_moneda_montos
           and old.moneda_montos <=> new.moneda_montos
           ) then
               call av30_param_suelo.check_valores_suelo_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_suelo.before_valores_suelo_delete 
before delete on av30_param_suelo.valores_suelo
    for each row call av30_param_suelo.check_valores_suelo_no_usado(old.id);
//

-- tabla valor_suelo

create trigger av30_param_suelo.before_valor_suelo_insert 
before insert on av30_param_suelo.valor_suelo
    for each row call av30_param_suelo.check_valores_suelo_no_usado(new.id_valores_suelo);
//

create trigger av30_param_suelo.before_valor_suelo_update 
before update on av30_param_suelo.valor_suelo
    for each row call av30_param_suelo.check_valores_suelo_no_usado(old.id_valores_suelo);
//

create trigger av30_param_suelo.before_valor_suelo_delete 
before delete on av30_param_suelo.valor_suelo
    for each row call av30_param_suelo.check_valores_suelo_no_usado(old.id_valores_suelo);
//

delimiter ;
