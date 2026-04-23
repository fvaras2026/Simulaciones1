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
    declare l_calcula_contribuciones int;
    declare l_ano_depreciacion int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_err_code int;
    declare l_err_msg text;
    declare l_cur_comuna cursor for
     select codigo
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
    
    /*
    -- por ahora, para poder invocar reav_procesa
    update tarea set fin = null where id_proceso = p_id_proceso and tarea = 'reav_procesa';
    if avaluo30.tarea_cerrada(p_id_proceso, '0', 'reav_procesa') then
        leave proc_label;
    end if;
    call avaluo30.inicia_reinicia_tarea(p_id_proceso, '0', 'reav_procesa');
    commit;
    */

    select ts.procesa_suelo,
           ts.procesa_terreno,
           s.usa_ml_construccion,
           case when coalesce(s.tasa1, 0) > 0 then 1 else 0 end,
           case when pp.ano_depreciacion is not null then pp.ano_depreciacion
                when pp.es_simulacion0 = 0 then pp.ano_proceso
                else eb.ano
           end
      into l_procesa_suelo,
           l_procesa_terreno,
           l_usa_ml_construccion,
           l_calcula_contribuciones,
           l_ano_depreciacion
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.serie ts
            on ts.codigo = e.serie
           and ts.detalle = coalesce(e.detalle, '')
      left join av30_proceso.eac eb
            on eb.eac = e.eac_base
     where s.id = p_id_proceso;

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
            call avaluo30.calcula_factor_frente_fondo_comuna(              p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_factor_superficie_funcion_comuna(        p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_factor_superficie_tramos_comuna(         p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_factor_superficie_tramos_generico_comuna(p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_avaluo_terreno_comuna(                   p_id_proceso, l_cod_comuna);
        end if;

        -- calcula avaluo de construccion
        call avaluo30.calcula_factor_depreciacion_comuna(       p_id_proceso, l_ano_depreciacion, l_cod_comuna);
        call avaluo30.calcula_factor_construccion_altura_comuna(p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_construccion_comuna(       p_id_proceso, l_cod_comuna);
        if coalesce(l_usa_ml_construccion, 0) = 1 then
            -- version machine learning
            call avaluo30.calcula_avaluo_construccion_ml_comuna(p_id_proceso, l_cod_comuna);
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
        call avaluo30.calcula_avaluo_lineas_comuna(p_id_proceso, l_procesa_suelo, l_procesa_terreno, l_cod_comuna);
        call avaluo30.calcula_avaluo_bc_comuna(    p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_hijos_comuna( p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_total_comuna( p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    call avaluo30.registra_tasas_proceso(p_id_proceso);
    commit;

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
        call avaluo30.calcula_exencion_linea_comuna(          p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_destino_comuna(        p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_factor_dfl2_500_comuna(p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_factor_comuna(         p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_hijos_comuna(          p_id_proceso, l_cod_comuna);
        -- TODO: calculo de exencion plena puede pasar a ser un join en calculo avaluo exento,
        --       como en version Oracle
        call avaluo30.calcula_exencion_plenos_derechos_comuna(p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_exento_comuna(           p_id_proceso, l_cod_comuna);

        -- calcula contribuciones
        -- if l_calcula_contribuciones = 1 then
            call avaluo30.calcula_cuota_base_comuna(          p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_cuota_sag_comuna(           p_id_proceso, l_cod_comuna);
            call avaluo30.calcula_cuota_semestral_comuna(     p_id_proceso, l_cod_comuna);
            call avaluo30.registra_tipo_carta(                p_id_proceso, l_cod_comuna);
        -- end if;

        -- completa informacion de predios para reportes SAS
        
        -- por ahora insert, TODO: cambiar para que al comienzo haya un insert general
        -- en av30_simulacion_ext.predio, y luego haya update con las diferentes caracteristicas
        -- (se aparta de modelo funcional - solo inserts -, pero solo para generar datos para SAS)
        -- call registra_sim_predios_ext_comuna(    p_id_proceso, l_cod_comuna);
        -- call registra_ah_predios_comuna(         p_id_proceso, l_cod_comuna);
        -- call registra_factores_predios_comuna(   p_id_proceso, l_cod_comuna);
        -- call registra_bien_comun_predios_comuna( p_id_proceso, l_cod_comuna);
        commit;

        -- call avaluo30.consolida_result_predios_comuna(        p_id_proceso, l_cod_comuna);
        -- call avaluo30.consolida_result_lineas_comuna(         p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    -- call avaluo30.cierra_tarea(p_id_proceso, '0', 'reav_procesa');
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

    select s.usa_ml_construccion
      into l_usa_ml_construccion
      from av30_proceso.proceso s
     where s.id = p_id_proceso;

    -- calcula avaluo terreno
    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_frente_fondo');
    end if;
    call avaluo30.calcula_factor_frente_fondo_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_frente_fondo');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_superficie_tramos');
    end if;
    call avaluo30.calcula_factor_superficie_tramos_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_superficie_tramos');
    end if;
    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_superficie_tramos_generico');
    end if;
    call avaluo30.calcula_factor_superficie_tramos_generico_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_superficie_tramos_generico');
    end if;
    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_factor_superficie_funcion');
    end if;
    call avaluo30.calcula_factor_superficie_funcion_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_factor_superficie_funcion');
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
    call avaluo30.calcula_factor_construccion_altura_todo(p_id_proceso);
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
    commit;

    if coalesce(l_usa_ml_construccion, 0) = 1 then
        -- version machine learning
        if p_print_log = 1 then
            call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_construccion_ml');
        end if;
        call avaluo30.calcula_avaluo_construccion_ml_todo(p_id_proceso);
        if p_print_log = 1 then
            call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_construccion_ml');
        end if;
        commit;
    end if;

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
    call avaluo30.calcula_avaluo_hijos_todo(p_id_proceso);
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
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_exencion_linea');
    end if;
    call avaluo30.calcula_exencion_linea_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_exencion_linea');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_exencion_destino');
    end if;
    call avaluo30.calcula_exencion_destino_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_exencion_destino');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_exencion_factor_dfl2_500');
    end if;
    call avaluo30.calcula_exencion_factor_dfl2_500_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_exencion_factor_dfl2_500');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_exencion_factor');
    end if;
    call avaluo30.calcula_exencion_factor_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_exencion_factor');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_exencion_hijos');
    end if;
    call avaluo30.calcula_exencion_hijos_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_exencion_hijos');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_exencion_plenos_derechos');
    end if;
    call avaluo30.calcula_exencion_plenos_derechos_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_exencion_plenos_derechos');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_avaluo_exento');
    end if;
    call avaluo30.calcula_avaluo_exento_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_avaluo_exento');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_cuota_base');
    end if;
    call avaluo30.calcula_cuota_base_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_cuota_base');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_cuota_sag');
    end if;
    call avaluo30.calcula_cuota_sag_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_cuota_sag');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'calcula_cuota_semestral');
    end if;
    call avaluo30.calcula_cuota_semestral_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'calcula_cuota_semestral');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'consolida_result_predios');
    end if;
    call avaluo30.consolida_result_predios_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'consolida_result_predios');
    end if;
    commit;

    if p_print_log = 1 then
        call avaluo30.inicia_tarea(p_id_proceso, '-', 'consolida_result_lineas');
    end if;
    call avaluo30.consolida_result_lineas_todo(p_id_proceso);
    if p_print_log = 1 then
        call avaluo30.cierra_tarea(p_id_proceso, '-', 'consolida_result_lineas');
    end if;
    commit;
end;
//

delimiter ;
