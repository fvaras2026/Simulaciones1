drop procedure if exists av30_param_terreno.check_valores_terreno_no_usado;
drop trigger   if exists av30_param_terreno.before_valores_terreno_delete;
drop trigger   if exists av30_param_terreno.before_valores_terreno_update;
drop trigger   if exists av30_param_terreno.before_valor_area_homogenea_delete;
drop trigger   if exists av30_param_terreno.before_valor_area_homogenea_insert;
drop trigger   if exists av30_param_terreno.before_valor_area_homogenea_update;

delimiter //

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

-- tabla valor_area_homogenea

create trigger av30_param_terreno.before_valor_area_homogenea_insert 
before insert on av30_param_terreno.valor_area_homogenea
    for each row call av30_param_terreno.check_valores_terreno_no_usado(new.id_valores_terreno);
//

create trigger av30_param_terreno.before_valor_area_homogenea_update 
before update on av30_param_terreno.valor_area_homogenea
    for each row call av30_param_terreno.check_valores_terreno_no_usado(old.id_valores_terreno);
//

create trigger av30_param_terreno.before_valor_area_homogenea_delete 
before delete on av30_param_terreno.valor_area_homogenea
    for each row call av30_param_terreno.check_valores_terreno_no_usado(old.id_valores_terreno);
//

delimiter ;
