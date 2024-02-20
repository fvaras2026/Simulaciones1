drop procedure if exists av30_param_terreno.check_datos_terreno_lineas_no_usado;
drop procedure if exists av30_param_terreno.check_datos_terreno_predios_no_usado;
drop procedure if exists av30_param_terreno.check_valores_terreno_no_usado;
drop trigger   if exists av30_param_terreno.before_datos_terreno_lineas_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_lineas_update;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_insert;
drop trigger   if exists av30_param_terreno.before_datos_terreno_linea_update;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predios_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predios_update;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_delete;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_insert;
drop trigger   if exists av30_param_terreno.before_datos_terreno_predio_update;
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
    for each row call av30_param_terreno.check_datos_terreno_lineas_no_usado(new.id_terreno_lineas);
//

create trigger av30_param_terreno.before_datos_terreno_linea_update 
before update on av30_param_terreno.datos_terreno_linea
    for each row call av30_param_terreno.check_datos_terreno_lineas_no_usado(old.id_terreno_lineas);
//

create trigger av30_param_terreno.before_datos_terreno_linea_delete 
before delete on av30_param_terreno.datos_terreno_linea
    for each row call av30_param_terreno.check_datos_terreno_lineas_no_usado(old.id_terreno_lineas);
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
    for each row call av30_param_terreno.check_datos_terreno_predios_no_usado(new.id_terreno_predios);
//

create trigger av30_param_terreno.before_datos_terreno_predio_update 
before update on av30_param_terreno.datos_terreno_predio
    for each row call av30_param_terreno.check_datos_terreno_predios_no_usado(old.id_terreno_predios);
//

create trigger av30_param_terreno.before_datos_terreno_predio_delete 
before delete on av30_param_terreno.datos_terreno_predio
    for each row call av30_param_terreno.check_datos_terreno_predios_no_usado(old.id_terreno_predios);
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
    for each row call av30_param_terreno.check_valores_terreno_no_usado(new.id_valores_terreno);
//

create trigger av30_param_terreno.before_valor_terreno_update 
before update on av30_param_terreno.valor_terreno
    for each row call av30_param_terreno.check_valores_terreno_no_usado(old.id_valores_terreno);
//

create trigger av30_param_terreno.before_valor_terreno_delete 
before delete on av30_param_terreno.valor_terreno
    for each row call av30_param_terreno.check_valores_terreno_no_usado(old.id_valores_terreno);
//

delimiter ;
