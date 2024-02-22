drop procedure if exists av30_param_terreno.check_datos_terreno_lineas_no_usado;
drop trigger   if exists av30_param_terreno.before_datos_terreno_lineas_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_lineas_update;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_insert;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_update;

drop procedure if exists av30_param_terreno.check_datos_terreno_predios_no_usado;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predios_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predios_update;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_insert;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_update;

drop procedure if exists av30_param_terreno.check_factores_altura_no_usado;
drop trigger   if exists av30_param_terreno.before_factores_altura_delete;
drop trigger   if exists av30_param_terreno.before_factores_altura_update;
drop trigger   if exists av30_param_terreno.before_factor_altura_delete;
drop trigger   if exists av30_param_terreno.before_factor_altura_insert;
drop trigger   if exists av30_param_terreno.before_factor_altura_update;

drop procedure if exists av30_param_terreno.check_factores_superficie_no_usado;
drop trigger   if exists av30_param_terreno.before_factores_superficie_delete;
drop trigger   if exists av30_param_terreno.before_factores_superficie_update;
drop trigger   if exists av30_param_terreno.before_factor_superficie_delete;
drop trigger   if exists av30_param_terreno.before_factor_superficie_insert;
drop trigger   if exists av30_param_terreno.before_factor_superficie_update;

drop procedure if exists av30_param_terreno.check_valores_terreno_no_usado;
drop trigger   if exists av30_param_terreno.before_valores_terreno_delete;
drop trigger   if exists av30_param_terreno.before_valores_terreno_update;
drop trigger   if exists av30_param_terreno.before_valor_terreno_delete;
drop trigger   if exists av30_param_terreno.before_valor_terreno_insert;
drop trigger   if exists av30_param_terreno.before_valor_terreno_update;

delimiter //

-- tabla datos_terreno_lineas

create procedure av30_param_terreno.check_datos_terreno_lineas_no_usado(p_id_datos_terreno_lineas int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_datos_terreno_lineas = p_id_datos_terreno_lineas) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_terreno.datos_terreno_lineas usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_terreno.before_datos_terreno_lineas_update 
before update on av30_param_terreno.datos_terreno_lineas
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_terreno.check_datos_terreno_lineas_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_terreno.before_datos_terreno_lineas_delete 
before delete on av30_param_terreno.datos_terreno_lineas
    for each row call av30_param_terreno.check_datos_terreno_lineas_no_usado(old.id);
//

-- tabla datos_terreno_linea

create trigger av30_param_terreno.before_datos_terreno_linea_insert 
before insert on av30_param_terreno.datos_terreno_linea
    for each row call av30_param_terreno.check_datos_terreno_lineas_no_usado(new.id);
//

create trigger av30_param_terreno.before_datos_terreno_linea_update 
before update on av30_param_terreno.datos_terreno_linea
    for each row call av30_param_terreno.check_datos_terreno_lineas_no_usado(old.id);
//

create trigger av30_param_terreno.before_datos_terreno_linea_delete 
before delete on av30_param_terreno.datos_terreno_linea
    for each row call av30_param_terreno.check_datos_terreno_lineas_no_usado(old.id);
//

-- tabla datos_terreno_predios

create procedure av30_param_terreno.check_datos_terreno_predios_no_usado(p_id_datos_terreno_predios int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_datos_terreno_predios = p_id_datos_terreno_predios) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_terreno.datos_terreno_predios usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_terreno.before_datos_terreno_predios_update 
before update on av30_param_terreno.datos_terreno_predios
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_terreno.check_datos_terreno_predios_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_terreno.before_datos_terreno_predios_delete 
before delete on av30_param_terreno.datos_terreno_predios
    for each row call av30_param_terreno.check_datos_terreno_predios_no_usado(old.id);
//

-- tabla datos_terreno_predio

create trigger av30_param_terreno.before_datos_terreno_predio_insert 
before insert on av30_param_terreno.datos_terreno_predio
    for each row call av30_param_terreno.check_datos_terreno_predios_no_usado(new.id);
//

create trigger av30_param_terreno.before_datos_terreno_predio_update 
before update on av30_param_terreno.datos_terreno_predio
    for each row call av30_param_terreno.check_datos_terreno_predios_no_usado(old.id);
//

create trigger av30_param_terreno.before_datos_terreno_predio_delete 
before delete on av30_param_terreno.datos_terreno_predio
    for each row call av30_param_terreno.check_datos_terreno_predios_no_usado(old.id);
//

-- tabla factores_altura

create procedure av30_param_terreno.check_factores_altura_no_usado(p_id_factores_altura int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_factores_altura = p_id_factores_altura) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_terreno.factores_altura usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_terreno.before_factores_altura_update 
before update on av30_param_terreno.factores_altura
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_terreno.check_factores_altura_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_terreno.before_factores_altura_delete 
before delete on av30_param_terreno.factores_altura
    for each row call av30_param_terreno.check_factores_altura_no_usado(old.id);
//

-- tabla factor_altura

create trigger av30_param_terreno.before_factor_altura_insert 
before insert on av30_param_terreno.factor_altura
    for each row call av30_param_terreno.check_factores_altura_no_usado(new.id);
//

create trigger av30_param_terreno.before_factor_altura_update 
before update on av30_param_terreno.factor_altura
    for each row call av30_param_terreno.check_factores_altura_no_usado(old.id);
//

create trigger av30_param_terreno.before_factor_altura_delete 
before delete on av30_param_terreno.factor_altura
    for each row call av30_param_terreno.check_factores_altura_no_usado(old.id);
//

-- tabla factores_superficie

create procedure av30_param_terreno.check_factores_superficie_no_usado(p_id_factores_superficie int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_factores_superficie = p_id_factores_superficie) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_terreno.factores_superficie usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_terreno.before_factores_superficie_update 
before update on av30_param_terreno.factores_superficie
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           ) then
               call av30_param_terreno.check_factores_superficie_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_terreno.before_factores_superficie_delete 
before delete on av30_param_terreno.factores_superficie
    for each row call av30_param_terreno.check_factores_superficie_no_usado(old.id);
//

-- tabla factor_superficie

create trigger av30_param_terreno.before_factor_superficie_insert 
before insert on av30_param_terreno.factor_superficie
    for each row call av30_param_terreno.check_factores_superficie_no_usado(new.id);
//

create trigger av30_param_terreno.before_factor_superficie_update 
before update on av30_param_terreno.factor_superficie
    for each row call av30_param_terreno.check_factores_superficie_no_usado(old.id);
//

create trigger av30_param_terreno.before_factor_superficie_delete 
before delete on av30_param_terreno.factor_superficie
    for each row call av30_param_terreno.check_factores_superficie_no_usado(old.id);
//

-- tabla valores_terreno

create procedure av30_param_terreno.check_valores_terreno_no_usado(p_id_valores_terreno int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_valores_terreno = p_id_valores_terreno) then
            signal sqlstate '45000' 
               set message_text = 'av30_param_terreno.valores_terreno usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_param_terreno.before_valores_terreno_update 
before update on av30_param_terreno.valores_terreno
    for each row
    begin
        if not(old.id = new.id 
           and old.eac = new.eac 
           and old.tipo_moneda_montos <=> new.tipo_moneda_montos
           and old.moneda_montos <=> new.moneda_montos
           ) then
               call av30_param_terreno.check_valores_terreno_no_usado(old.id);
        end if;
    end;
//

create trigger av30_param_terreno.before_valores_terreno_delete 
before delete on av30_param_terreno.valores_terreno
    for each row call av30_param_terreno.check_valores_terreno_no_usado(old.id);
//

-- tabla valor_terreno

create trigger av30_param_terreno.before_valor_terreno_insert 
before insert on av30_param_terreno.valor_terreno
    for each row call av30_param_terreno.check_valores_terreno_no_usado(new.id);
//

create trigger av30_param_terreno.before_valor_terreno_update 
before update on av30_param_terreno.valor_terreno
    for each row call av30_param_terreno.check_valores_terreno_no_usado(old.id);
//

create trigger av30_param_terreno.before_valor_terreno_delete 
before delete on av30_param_terreno.valor_terreno
    for each row call av30_param_terreno.check_valores_terreno_no_usado(old.id);
//

delimiter ;
