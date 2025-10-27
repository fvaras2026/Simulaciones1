drop procedure if exists av30_proceso.check_param_proceso_no_usado;
drop trigger   if exists av30_proceso.before_param_proceso_delete;
drop trigger   if exists av30_proceso.before_param_proceso_update;

drop procedure if exists av30_proceso.check_param_compuesto_no_usado;
drop trigger   if exists av30_proceso.before_param_compuesto_delete;
drop trigger   if exists av30_proceso.before_param_compuesto_update;

drop trigger   if exists av30_proceso.before_factor_avaluo_global_delete;
drop trigger   if exists av30_proceso.before_factor_avaluo_global_insert;
drop trigger   if exists av30_proceso.before_factor_avaluo_global_update;

drop trigger   if exists av30_proceso.before_proceso_insert;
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
           and old.ano_proceso <=> new.ano_proceso
           and old.moneda_simulacion <=> new.moneda_simulacion
           and old.beneficio_casa_patronal <=> new.beneficio_casa_patronal
           and old.moneda_beneficio_casa_patronal <=> new.moneda_beneficio_casa_patronal
           and old.monto_exencion <=> new.monto_exencion
           and old.moneda_monto_exencion <=> new.moneda_monto_exencion
           and old.monto_cambio_tasa <=> new.monto_cambio_tasa
           and old.moneda_monto_cambio_tasa <=> new.moneda_monto_cambio_tasa
           and old.exencion_plenos_derechos <=> new.exencion_plenos_derechos
           and old.moneda_exencion_plenos_derechos <=> new.moneda_exencion_plenos_derechos
           and old.cuota_base_minima <=> new.cuota_base_minima
           and old.moneda_cuota_base_minima <=> new.moneda_cuota_base_minima
           and old.cuota_vigente_minima <=> new.cuota_vigente_minima
           and old.moneda_cuota_vigente_minima <=> new.moneda_cuota_vigente_minima
           and old.usa_datos_catastro <=> new.usa_datos_catastro
           and old.calcula_factor_frente_fondo <=> new.calcula_factor_frente_fondo) then
               call av30_proceso.check_param_proceso_no_usado(old.id);
        end if;
    end;
//

-- tabla param_compuesto

create procedure av30_proceso.check_param_compuesto_no_usado(p_id_param int) 
    begin
        if exists(select 1 
                    from av30_proceso.proceso s 
                   where p_id_param in (
                                        -- param generales
                                        s.id_param_factor_avaluo_global,
                                        -- param suelo (agricola)
                                        s.id_param_factor_distancia_camino,
                                        s.id_param_valor_suelo,
                                        -- param terreno (no agricola)
                                        s.id_param_datos_terreno_linea,
                                        s.id_param_datos_terreno_predio,
                                        s.id_param_factor_altura,
                                        s.id_param_factor_superficie,
                                        s.id_param_valor_terreno,
                                        -- param construccion
                                        s.id_param_factor_comercial,
                                        s.id_param_factor_construccion,
                                        s.id_param_factor_depreciacion,
                                        s.id_param_valor_construccion,
                                        -- param giro
                                        s.id_param_tasa
                                        )) then
            signal sqlstate '45000' 
               set message_text = 'av30_proceso.param_compuesto usado en simulaciones, no modificable!';
        end if;
    end;
//

create trigger av30_proceso.before_param_compuesto_update 
before update on av30_proceso.param_compuesto
    for each row
    begin
        if not(old.id = new.id 
           and old.nombre = new.nombre
           and old.eac = new.eac 
           ) then
               call av30_proceso.check_param_compuesto_no_usado(old.id);
        end if;

        -- no resulta, probar si es posible llevar esto a un trigger after
        -- Error Code: 1442. Can't update table 'param_compuesto' in stored function/trigger because it is already used by statement which invoked this stored function/trigger.	0.0047 sec
        /*
        if new.activo = 1 then
            update av30_proceso.param_compuesto pc
               set activo = 0
             where pc.eac = new.eac
               and pc.nombre = new.nombre
               and pc.activo = 1;
        end if;
        */
    end;
//

create trigger av30_proceso.before_param_compuesto_delete 
before delete on av30_proceso.param_compuesto
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id);
//

-- tabla eac_base

create trigger av30_proceso.before_factor_avaluo_global_insert 
before insert on av30_proceso.factor_avaluo_global
    for each row call av30_proceso.check_param_compuesto_no_usado(new.id_param);
//

create trigger av30_proceso.before_factor_avaluo_global_update 
before update on av30_proceso.factor_avaluo_global
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

create trigger av30_proceso.before_factor_avaluo_global_delete 
before delete on av30_proceso.factor_avaluo_global
    for each row call av30_proceso.check_param_compuesto_no_usado(old.id_param);
//

-- tabla proceso

create trigger av30_proceso.before_proceso_insert before insert on av30_proceso.proceso
    for each row
    begin
        set new.descripcion = replace(new.descripcion, '{sim}', truncate(new.simulacion, 0));
    end;
//

create trigger av30_proceso.before_proceso_update before update on av30_proceso.proceso
    for each row
    begin
        if old.id <> -1 and 
           not(old.id = new.id and 
               old.eac <=> new.eac and
               old.id_param_proceso <=> new.id_param_proceso and
               old.tasa <=> new.tasa and
               old.id_catastro <=> new.id_catastro and
               old.tipo <=> new.tipo) and
           exists(select 1 from av30_simulacion.predio p where p.id_proceso = new.id_avaluo)
            then
               signal sqlstate '45000' 
                  set message_text = 'av30_proceso.proceso usado en simulaciones, no modificable!';
        end if;

        if old.id <> -1 and 
           not(old.id_avaluo <=> new.id_avaluo) and
           exists(select 1 from av30_simulacion.predio p where p.id_proceso = new.id_avaluo)
            then
               signal sqlstate '45000' 
                  set message_text = 'av30_proceso.proceso usado en simulaciones, no modificable!';
        end if;
    end;
//

delimiter ;
