-- reav_procesa: procesa reavaluo (sobre una base creada previamente)

delimiter ;
drop procedure if exists avaluo30.reav_procesa;
drop procedure if exists avaluo30.reav_procesa_todo;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.reav_procesa(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_procesa_suelo int;
    declare l_procesa_terreno int;
    declare l_usa_ml_construccion int;
    declare l_usa_parametros_terreno int;
    declare l_calcula_factor_frente_fondo int;
    declare l_calcula_montos_exencion int;
    declare l_calcula_contribuciones int;
    declare l_ano_depreciacion int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_err_code int;
    declare l_err_msg text;
    declare l_cur_comuna cursor for
     -- select cod_comuna
     select codigo
       -- from av30_general.comuna_proceso
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    /*
    declare exit handler for sqlexception
    begin
        get diagnostics condition 1
            l_err_code = mysql_errno,
            l_err_msg = message_text;
        
        rollback;

        insert into avaluo30.error_log(err_code, err_msg)
        values (l_err_code, l_err_msg);

        commit;

        signal sqlstate '45000'
           -- set message_text = 'error en reav_procesa';
           set message_text = l_err_msg;
    end;
    */

    set autocommit = 0;
    
    start transaction;
    
    -- por ahora, para poder invocar reav_procesa
    update tarea set fin = null where id_proceso = p_id_proceso and tarea = 'reav_procesa';
    
    if avaluo30.tarea_cerrada(p_id_proceso, '0', 'reav_procesa') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_proceso, '0', 'reav_procesa');
    commit;
    
    select ts.procesa_suelo,
           ts.procesa_terreno,
           s.usa_ml_construccion,
           pp.calcula_factor_frente_fondo,
           case when pp.monto_exencion is null then 1 else 0 end,
           case when coalesce(s.tasa, 0) > 0 then 1 else 0 end,
           case when pp.ano_depreciacion is not null then pp.ano_depreciacion
                when pp.es_simulacion0 = 0 then pp.ano_proceso
                else eb.ano
           end
      into l_procesa_suelo,
           l_procesa_terreno,
           l_usa_ml_construccion,
           l_calcula_factor_frente_fondo,
           l_calcula_montos_exencion,
           l_calcula_contribuciones,
           l_ano_depreciacion
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.tipo_serie ts
            on ts.codigo = e.serie
           and ts.detalle = coalesce(e.detalle, '')
      left join av30_proceso.eac eb
            on eb.eac = e.eac_base
     where s.id = p_id_proceso;

    set l_calcula_factor_frente_fondo := avaluo30.coeficiente_a_evaluar(p_id_proceso, 'FREFO');

    -- calculo de avaluo lineas por comuna
    open l_cur_comuna;
    avaluo_lineas_loop: loop
        call avaluo30.detiene_proceso_si_req(p_id_proceso);

        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave avaluo_lineas_loop;
        end if;

        start transaction;

        -- TODO: incorporar determinacion de tipo SNE
        --       (es parte de la simulacion y no de la carga de catastro, pq hace uso de la ubicacion,
        --        que puede cambiar en una simulacion)
        -- determina tipo SNE
        -- call calcula_tipo_sne(p_id_proceso, l_cod_comuna);

        -- calcula factores de suelo
        if l_procesa_suelo = 1 then
            call avaluo30.calcula_factor_distancia_camino(p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_avaluo_suelo(           p_id_proceso, l_cod_comuna);
        end if;

        -- calcula avaluo de terreno
        if l_procesa_terreno = 1 then
            if l_calcula_factor_frente_fondo <> 0 then
                call avaluo30.calcula_factor_frente_fondo(p_id_proceso, l_cod_comuna);
            end if;
            call avaluo30.calcula_factor_superficie(      p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_avaluo_terreno(         p_id_proceso, l_cod_comuna);
        end if;

        -- calcula avaluo de construccion
        if coalesce(l_usa_ml_construccion, 0) = 1 then
            -- version machine learning
            call avaluo30.calcula_avaluo_construccion_ml(p_id_proceso, l_cod_comuna);
        else
            -- version coeficientes de negocio
            call avaluo30.calcula_factor_depreciacion(p_id_proceso, l_ano_depreciacion, l_cod_comuna);
            call avaluo30.calcula_factor_pisos(       p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_avaluo_construccion(p_id_proceso, l_cod_comuna);
        end if;
        commit;
    end loop;
    close l_cur_comuna;

    -- calculo de avaluo predios por comuna
    -- (tiene que ser un ciclo separado del de lineas,
    -- para que todas las lineas esten avaluadas al momento del avaluo del predio,
    -- considerando que hay predios que tienen lineas en comunas diferentes)
    set l_done := false;
    open l_cur_comuna;
    avaluo_predios_loop: loop
        call avaluo30.detiene_proceso_si_req(p_id_proceso);

        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave avaluo_predios_loop;
        end if;

        start transaction;
        call avaluo30.calcula_avaluo_lineas(p_id_proceso, l_procesa_suelo, l_procesa_terreno, l_cod_comuna);
        call avaluo30.calcula_avaluo_bc(    p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_partes(p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_total( p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    /*
    -- calculo de montos exento y de cambio de tasa
    -- TODO: revisar esto, en funcion de refactoring!
    start transaction;
    if l_calcula_montos_exencion = 1 then
        call avaluo30.calcula_montos_exencion(p_id_proceso);
    else
        update av30_proceso.proceso s
          join av30_proceso.eac eac
                on eac.eac = s.eac
          join av30_proceso.param_proceso pp
                on pp.id = s.id_param_proceso
          left join av30_general.cambio_moneda inf
                on inf.moneda1 = pp.moneda_monto_exencion
               and inf.moneda2 = eac.moneda
          left join av30_general.cambio_moneda def
                on def.moneda1 = eac.moneda
               and def.moneda2 = pp.moneda_monto_exencion
           set s.monto_exencion_ext = pp.monto_exencion * coalesce(inf.factor_actualizacion, 1) / coalesce(def.factor_actualizacion, 1)
         where s.id = p_id_proceso;
    end if;
    commit;
    */

    call avaluo30.registra_tasas_proceso(p_id_proceso);
    commit;

    -- se registran las tasas por comuna y destino
    -- (debe hacerse despues del calculo de montos de exencion,
    -- que modifica los puntos de cambio de tasa)
    -- call registra_tasas(p_id_proceso);
    -- TODO: registrar tasas en tabla av30_param_giro.tasas
    --       a partir de parametros (usando monto exencion calculado,
    --       si corresponde)

    -- calculo de avaluo exento y contribuciones por comuna
    set l_done := false;
    open l_cur_comuna;
    contribuciones_loop: loop
        call avaluo30.detiene_proceso_si_req(p_id_proceso);

        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave contribuciones_loop;
        end if;

        start transaction;
        -- calcula avaluo exento predios
        call avaluo30.calcula_exencion_linea(          p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_destino(        p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_factor_dfl2_500(p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_factor(         p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_partes(         p_id_proceso, l_cod_comuna);
        -- TODO: calculo de exencion plena puede pasar a ser un join en calculo avaluo exento,
        --       como en version Oracle
        call avaluo30.calcula_exencion_plena(          p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_exento(           p_id_proceso, l_cod_comuna);

        -- calcula contribuciones
        -- if l_calcula_contribuciones = 1 then
            call avaluo30.calcula_cuota_base(          p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_cuota_sag(           p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_cuota_semestral(     p_id_proceso, l_cod_comuna);
            call avaluo30.registra_tipo_carta(         p_id_proceso, l_cod_comuna);
        -- end if;

        -- completa informacion de predios para reportes SAS
        
        -- por ahora insert, TODO: cambiar para que al comienzo haya un insert general
        -- en av30_simulacion_ext.predio, y luego haya update con las diferentes caracteristicas
        -- (se aparta de modelo funcional - solo inserts -, pero solo para generar datos para SAS)
        -- call registra_sim_predios_ext(   p_id_proceso, l_cod_comuna);
        -- call registra_ah_predios_comuna(         p_id_proceso, l_cod_comuna);
        -- call registra_factores_predios_comuna(   p_id_proceso, l_cod_comuna);
        -- call registra_bien_comun_predios_comuna( p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    call avaluo30.cierra_tarea(p_id_proceso, '0', 'reav_procesa');
    call avaluo30.inicia_tarea(p_id_proceso, '0', 'simulacion finalizada');
    call avaluo30.cierra_tarea(p_id_proceso, '0', 'simulacion finalizada');
    commit;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.reav_procesa_todo(
    p_id_proceso int,
    p_print_log int
) modifies sql data
begin
    declare l_usa_ml_construccion int;
    declare l_calcula_factor_frente_fondo int;

    select s.usa_ml_construccion
      into l_usa_ml_construccion
      from av30_proceso.proceso s
     where s.id = p_id_proceso;

    set l_calcula_factor_frente_fondo := avaluo30.coeficiente_a_evaluar(p_id_proceso, 'FREFO');

    -- calcula avaluo terreno
    if l_calcula_factor_frente_fondo <> 0 then
        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_frente_fondo');
        end if;
        call avaluo30.calcula_factor_frente_fondo_todo(p_id_proceso);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_frente_fondo');
        end if;
        commit;
    end if;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_superficie');
    end if;
    call avaluo30.calcula_factor_superficie_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_superficie');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_terreno');
    end if;
    call avaluo30.calcula_avaluo_terreno_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_terreno');
    end if;
    commit;

    -- calcula avaluo de construccion

    if coalesce(l_usa_ml_construccion, 0) = 1 then
        -- version machine learning
        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_construccion_ml');
        end if;
        call avaluo30.calcula_avaluo_construccion_ml_todo(p_id_proceso);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_construccion_ml');
        end if;
    else
        -- version coeficientes de negocio
        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_depreciacion');
        end if;
        call avaluo30.calcula_factor_depreciacion_todo(p_id_proceso);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_depreciacion');
        end if;
        commit;

        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_construccion_altura');
        end if;
        call avaluo30.calcula_factor_pisos_todo(p_id_proceso);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_construccion_altura');
        end if;
        commit;
    
        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_construccion');
        end if;
        call avaluo30.calcula_avaluo_construccion_todo(p_id_proceso);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_construccion');
        end if;
    end if;
    commit;


    -- consolida avaluo

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_lineas');
    end if;
    call avaluo30.calcula_avaluo_lineas_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_lineas');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_bc');
    end if;
    call avaluo30.calcula_avaluo_bc_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_bc');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_hijos');
    end if;
    call avaluo30.calcula_avaluo_partes_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_hijos');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_total');
    end if;
    call avaluo30.calcula_avaluo_total_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_total');
    end if;
    commit;

    call avaluo30.registra_tasas_proceso(p_id_proceso);
    -- TODO: completar...
end;
//

delimiter ;
