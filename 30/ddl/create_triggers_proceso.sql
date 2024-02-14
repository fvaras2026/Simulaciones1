drop procedure if exists av30_proceso.check_param_proceso_no_usado;
drop trigger   if exists av30_proceso.before_param_proceso_delete;
drop trigger   if exists av30_proceso.before_param_proceso_update;
drop trigger   if exists av30_proceso.before_proceso_update;

delimiter //

-- tabla param_proceso

create procedure av30_proceso.check_param_proceso_no_usado(p_id_param_proceso int) 
    begin
        if exists(select 1 from av30_proceso.proceso s where s.id_param_proceso = p_id_param_proceso) then
            signal sqlstate '45000' 
               set message_text = 'av30_proceso.param_proceso usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_proceso.before_param_proceso_delete before delete on av30_proceso.param_proceso
    for each row call av30_proceso.check_param_proceso_no_usado(old.id);
//

create trigger av30_proceso.before_param_proceso_update before update on av30_proceso.param_proceso
    for each row 
    begin
        if not(old.id = new.id
           and old.eac <=> new.eac
           and old.es_simulacion0 <=> new.es_simulacion0
           and old.factor_terreno <=> new.factor_terreno
           and old.factor_construccion <=> new.factor_construccion
           and old.ano_depreciacion <=> new.ano_depreciacion
           and old.moneda_simulacion <=> new.moneda_simulacion
           and old.beneficio_casa_patronal <=> new.beneficio_casa_patronal
           and old.moneda_beneficio_casa_patronal <=> new.moneda_beneficio_casa_patronal
           and old.monto_exencion <=> new.monto_exencion
           and old.moneda_monto_exencion <=> new.moneda_monto_exencion
           and old.monto_tasa_baja <=> new.monto_tasa_baja
           and old.moneda_monto_tasa_baja <=> new.moneda_monto_tasa_baja
           and old.exencion_plenos_derechos <=> new.exencion_plenos_derechos
           and old.moneda_exencion_plenos_derechos <=> new.moneda_exencion_plenos_derechos
           and old.cuota_base_minima <=> new.cuota_base_minima
           and old.moneda_cuota_base_minima <=> new.moneda_cuota_base_minima
           and old.usa_datos_catastro <=> new.usa_datos_catastro
           and old.calcula_factor_frente_fondo <=> new.calcula_factor_frente_fondo) then
               call av30_proceso.check_param_proceso_no_usado(old.id);
        end if;
    end;
//

-- tabla proceso

create trigger av30_proceso.before_proceso_update before update on av30_proceso.proceso
    for each row
    begin
        if old.id <> -1 and not(
           old.id = new.id and 
           old.eac <=> new.eac and
           old.id_param_proceso <=> new.id_param_proceso and
           old.tasa <=> new.tasa and
           old.id_catastro <=> new.id_catastro and
           old.id_avaluo <=> new.id_avaluo and
           old.tipo <=> new.tipo) then
               signal sqlstate '45000' 
                  set message_text = 'av30_proceso.proceso usado en simulaciones, no modificable!';
        end if;
    end;

delimiter ;
