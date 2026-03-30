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
           and old.usa_datos_catastro <=> new.usa_datos_catastro then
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
               old.tasa1 <=> new.tasa1 and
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

        if old.id_param_bam <=> new.id_param_bam then
            if new.id_param_bam = -1 then
                set new.id_param_bam = null;
            elseif new.id_param_bam = 0 then
                set new.id_param_bam = avaluo30.get_param_compuesto_activo(new.eac, 'bam');
            end if;
        end if;
    
        if old.id_param_coef_construccion_ml <=> new.id_param_coef_construccion_ml then
            if new.id_param_coef_construccion_ml = -1 then
                set new.id_param_coef_construccion_ml = null;
            elseif new.id_param_coef_construccion_ml = 0 then
                set new.id_param_coef_construccion_ml = avaluo30.get_param_compuesto_activo(new.eac, 'coef_construccion_ml');
            end if;
        end if;
    
        if old.id_param_comuna_exenta <=> new.id_param_comuna_exenta then
            if new.id_param_comuna_exenta = -1 then
                set new.id_param_comuna_exenta = null;
            elseif new.id_param_comuna_exenta = 0 then
                set new.id_param_comuna_exenta = avaluo30.get_param_compuesto_activo(new.eac, 'comuna_exenta');
            end if;
        end if;
    
        if old.id_param_damnificado <=> new.id_param_damnificado then
            if new.id_param_damnificado = -1 then
                set new.id_param_damnificado = null;
            elseif new.id_param_damnificado = 0 then
                set new.id_param_damnificado = avaluo30.get_param_compuesto_activo(new.eac, 'damnificado');
            end if;
        end if;
    
        if old.id_param_datos_terreno_linea <=> new.id_param_datos_terreno_linea then
            if new.id_param_datos_terreno_linea = -1 then
                set new.id_param_datos_terreno_linea = null;
            elseif new.id_param_datos_terreno_linea = 0 then
                set new.id_param_datos_terreno_linea = avaluo30.get_param_compuesto_activo(new.eac, 'datos_terreno_linea');
            end if;
        end if;
    
        if old.id_param_datos_terreno_predio <=> new.id_param_datos_terreno_predio then
            if new.id_param_datos_terreno_predio = -1 then
                set new.id_param_datos_terreno_predio = null;
            elseif new.id_param_datos_terreno_predio = 0 then
                set new.id_param_datos_terreno_predio = avaluo30.get_param_compuesto_activo(new.eac, 'datos_terreno_predio');
            end if;
        end if;
    
        if old.id_param_dfl2 <=> new.id_param_dfl2 then
            if new.id_param_dfl2 = -1 then
                set new.id_param_dfl2 = null;
            elseif new.id_param_dfl2 = 0 then
                set new.id_param_dfl2 = avaluo30.get_param_compuesto_activo(new.eac, 'dfl2');
            end if;
        end if;
    
        if old.id_param_exencion <=> new.id_param_exencion then
            if new.id_param_exencion = -1 then
                set new.id_param_exencion = null;
            elseif new.id_param_exencion = 0 then
                set new.id_param_exencion = avaluo30.get_param_compuesto_activo(new.eac, 'exencion');
            end if;
        end if;
    
        if old.id_param_factor_altura <=> new.id_param_factor_altura then
            if new.id_param_factor_altura = -1 then
                set new.id_param_factor_altura = null;
            elseif new.id_param_factor_altura = 0 then
                set new.id_param_factor_altura = avaluo30.get_param_compuesto_activo(new.eac, 'factor_altura');
            end if;
        end if;
    
        if old.id_param_factor_avaluo_global <=> new.id_param_factor_avaluo_global then
            if new.id_param_factor_avaluo_global = -1 then
                set new.id_param_factor_avaluo_global = null;
            elseif new.id_param_factor_avaluo_global = 0 then
                set new.id_param_factor_avaluo_global = avaluo30.get_param_compuesto_activo(new.eac, 'factor_avaluo_global');
            end if;
        end if;
    
        if old.id_param_factor_comercial <=> new.id_param_factor_comercial then
            if new.id_param_factor_comercial = -1 then
                set new.id_param_factor_comercial = null;
            elseif new.id_param_factor_comercial = 0 then
                set new.id_param_factor_comercial = avaluo30.get_param_compuesto_activo(new.eac, 'factor_comercial');
            end if;
        end if;
    
        -- TODO: renombrar a factor_grupo_comunal
        if old.id_param_factor_construccion <=> new.id_param_factor_construccion then
            if new.id_param_factor_construccion = -1 then
                set new.id_param_factor_construccion = null;
            elseif new.id_param_factor_construccion = 0 then
                set new.id_param_factor_construccion = avaluo30.get_param_compuesto_activo(new.eac, 'factor_construccion');
            end if;
        end if;
    
        if old.id_param_factor_construccion_altura <=> new.id_param_factor_construccion_altura then
            if new.id_param_factor_construccion_altura = -1 then
                set new.id_param_factor_construccion_altura = null;
            elseif new.id_param_factor_construccion_altura = 0 then
                set new.id_param_factor_construccion_altura = avaluo30.get_param_compuesto_activo(new.eac, 'factor_construccion_altura');
            end if;
        end if;
    
        if old.id_param_factor_depreciacion <=> new.id_param_factor_depreciacion then
            if new.id_param_factor_depreciacion = -1 then
                set new.id_param_factor_depreciacion = null;
            elseif new.id_param_factor_depreciacion = 0 then
                set new.id_param_factor_depreciacion = avaluo30.get_param_compuesto_activo(new.eac, 'factor_depreciacion');
            end if;
        end if;
    
        if old.id_param_factor_distancia_camino <=> new.id_param_factor_distancia_camino then
            if new.id_param_factor_distancia_camino = -1 then
                set new.id_param_factor_distancia_camino = null;
            elseif new.id_param_factor_distancia_camino = 0 then
                set new.id_param_factor_distancia_camino = avaluo30.get_param_compuesto_activo(new.eac, 'factor_distancia_camino');
            end if;
        end if;
    
        if old.id_param_factor_frente_fondo <=> new.id_param_factor_frente_fondo then
            if new.id_param_factor_frente_fondo = -1 then
                set new.id_param_factor_frente_fondo = null;
            elseif new.id_param_factor_frente_fondo = 0 then
                set new.id_param_factor_frente_fondo = avaluo30.get_param_compuesto_activo(new.eac, 'factor_frente_fondo');
            end if;
        end if;
    
        if old.id_param_factor_superficie <=> new.id_param_factor_superficie then
            if new.id_param_factor_superficie = -1 then
                set new.id_param_factor_superficie = null;
            elseif new.id_param_factor_superficie = 0 then
                set new.id_param_factor_superficie = avaluo30.get_param_compuesto_activo(new.eac, 'factor_superficie');
            end if;
        end if;
    
        if old.id_param_frente <=> new.id_param_frente then
            if new.id_param_frente = -1 then
                set new.id_param_frente = null;
            elseif new.id_param_frente = 0 then
                set new.id_param_frente = avaluo30.get_param_compuesto_activo(new.eac, 'frente');
            end if;
        end if;
    
        if old.id_param_sin_coef_altura <=> new.id_param_sin_coef_altura then
            if new.id_param_sin_coef_altura = -1 then
                set new.id_param_sin_coef_altura = null;
            elseif new.id_param_sin_coef_altura = 0 then
                set new.id_param_sin_coef_altura = avaluo30.get_param_compuesto_activo(new.eac, 'sin_coef_altura');
            end if;
        end if;
    
        if old.id_param_sin_sobretasa <=> new.id_param_sin_sobretasa then
            if new.id_param_sin_sobretasa = -1 then
                set new.id_param_sin_sobretasa = null;
            elseif new.id_param_sin_sobretasa = 0 then
                set new.id_param_sin_sobretasa = avaluo30.get_param_compuesto_activo(new.eac, 'sin_sobretasa');
            end if;
        end if;
    
        if old.id_param_sne <=> new.id_param_sne then
            if new.id_param_sne = -1 then
                set new.id_param_sne = null;
            elseif new.id_param_sne = 0 then
                set new.id_param_sne = avaluo30.get_param_compuesto_activo(new.eac, 'sne');
            end if;
        end if;
    
        if old.id_param_tipo_sne_carta <=> new.id_param_tipo_sne_carta then
            if new.id_param_tipo_sne_carta = -1 then
                set new.id_param_tipo_sne_carta = null;
            elseif new.id_param_tipo_sne_carta = 0 then
                set new.id_param_tipo_sne_carta = avaluo30.get_param_compuesto_activo(new.eac, 'tipo_sne_carta');
            end if;
        end if;
    
        if old.id_param_ubicacion <=> new.id_param_ubicacion then
            if new.id_param_ubicacion = -1 then
                set new.id_param_ubicacion = null;
            elseif new.id_param_ubicacion = 0 then
                set new.id_param_ubicacion = avaluo30.get_param_compuesto_activo(new.eac, 'ubicacion');
            end if;
        end if;
    
        if old.id_param_valor_construccion <=> new.id_param_valor_construccion then
            if new.id_param_valor_construccion = -1 then
                set new.id_param_valor_construccion = null;
            elseif new.id_param_valor_construccion = 0 then
                set new.id_param_valor_construccion = avaluo30.get_param_compuesto_activo(new.eac, 'valor_construccion');
            end if;
        end if;
    
        if old.id_param_valor_suelo <=> new.id_param_valor_suelo then
            if new.id_param_valor_suelo = -1 then
                set new.id_param_valor_suelo = null;
            elseif new.id_param_valor_suelo = 0 then
                set new.id_param_valor_suelo = avaluo30.get_param_compuesto_activo(new.eac, 'valor_suelo');
            end if;
        end if;
    
        if old.id_param_valor_terreno <=> new.id_param_valor_terreno then
            if new.id_param_valor_terreno = -1 then
                set new.id_param_valor_terreno = null;
            elseif new.id_param_valor_terreno = 0 then
                set new.id_param_valor_terreno = avaluo30.get_param_compuesto_activo(new.eac, 'valor_terreno');
            end if;
        end if;
    
    end;
//

delimiter ;
