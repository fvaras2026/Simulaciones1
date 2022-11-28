use avaluo20;

-- reav_procesa: procesa reavaluo (sobre una base creada previamente)

delimiter ;
drop procedure if exists reav_procesa;

delimiter //
create 
-- definer = jnavarro
procedure reav_procesa(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_usa_datos_catastro int;
    declare l_usa_parametros_terreno int;
    declare l_calcula_factor_frente_fondo int;
    declare l_calcula_contribuciones int;
    declare l_calcula_cuota_comparacion int;
    declare l_id_catastro int;
    declare l_ano_depreciacion int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    set autocommit = 0;
    
    select id_catastro
      into l_id_catastro
      from proceso
     where id = p_id_proceso;

    start transaction;
    
    -- por ahora, para poder invocar reav_procesa
    update tarea set fin = null where id_proceso = p_id_proceso and tarea = 'reav_procesa';
    
    if tarea_cerrada(p_id_proceso, '0', 'reav_procesa') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'reav_procesa');
    commit;
    
    select usa_datos_catastro,
           usa_parametros_terreno,
           calcula_factor_frente_fondo,
           calcula_contribuciones,
           calcula_cuota_comparacion,
           ano_depreciacion
      into l_usa_datos_catastro,
           l_usa_parametros_terreno,
           l_calcula_factor_frente_fondo,
           l_calcula_contribuciones,
           l_calcula_cuota_comparacion,
           l_ano_depreciacion
      from proceso
     where id = p_id_proceso;

    -- ciclo por comuna
    open l_cur_comuna;
    comuna_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop;
        end if;

        if tarea_cerrada(p_id_proceso, l_cod_comuna, 'reav_procesa, calculo avaluo comuna') then
            iterate comuna_loop;
        end if;

        start transaction;
        call inicia_tarea(p_id_proceso, l_cod_comuna, 'reav_procesa, calculo avaluo comuna');

        -- determina tipo SNE
        call calcula_tipo_sne(                 p_id_proceso, l_cod_comuna);

        -- registra datos terreno: cod_ah, cod_excepcion_ext, factor_excepcion_ext, factor_guia_terreno_ext
        if l_usa_parametros_terreno = 1 then
            call registra_datos_linea_terreno( p_id_proceso, l_cod_comuna);
        end if;

        -- registra ah predios (desde linea terreno, parte, o bien comun) (se lleva a ciclo 2, mas abajo)
        -- call registra_ah_predios_comuna(       p_id_proceso, l_cod_comuna);

        -- calcula factores de terreno
        call calcula_factor_altura(            p_id_proceso, l_cod_comuna);
        if l_calcula_factor_frente_fondo = 1 then
            call calcula_factor_frente_fondo(  p_id_proceso, l_cod_comuna);
        end if;
        call calcula_factor_superficie(        p_id_proceso, l_cod_comuna);
        call calcula_valor_terreno(            p_id_proceso, l_cod_comuna);

        -- calcula factores de construccion
        if l_usa_datos_catastro = 0 then
            call calcula_factor_comercial(     p_id_proceso, l_cod_comuna);
        end if;
        call calcula_factor_comunal(           p_id_proceso, l_cod_comuna);
        call calcula_factor_condicion_especial(p_id_proceso, l_cod_comuna);
        call calcula_factor_depreciacion(      p_id_proceso, l_ano_depreciacion, l_cod_comuna);
        call calcula_valor_construccion(       p_id_proceso, l_cod_comuna);

        -- calcula avaluo predios
        call calcula_avaluo_total(             p_id_proceso, l_cod_comuna);
        call calcula_avaluo_bienes_comunes(    p_id_proceso, l_cod_comuna);
        call calcula_avaluo_partes(            p_id_proceso, l_cod_comuna);

        call cierra_tarea(p_id_proceso, l_cod_comuna, 'reav_procesa, calculo avaluo comuna');
        commit;
    end loop;
    close l_cur_comuna;

    -- calcula montos proyectados
    start transaction;
    call calcula_avaluo_proyectado(p_id_proceso);
    commit;

    -- ciclo por comuna
    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop_2;
        end if;

        if tarea_cerrada(p_id_proceso, l_cod_comuna, 'reav_procesa, calculo contribuciones comuna') then
            iterate comuna_loop_2;
        end if;

        start transaction;
        call inicia_tarea(p_id_proceso, l_cod_comuna, 'reav_procesa, calculo contribuciones comuna');

        -- calcula avaluo exento predios
        call calcula_factor_exencion_comuna(     p_id_proceso, l_cod_comuna);
        call calcula_avaluo_exento_anterior(     p_id_proceso, l_cod_comuna);
        call calcula_avaluo_exento(              p_id_proceso, l_cod_comuna);
        
        -- calcula contribuciones
        if l_calcula_contribuciones = 1 then
            call insert_contribuciones(          p_id_proceso, l_cod_comuna);
            -- if l_calcula_cuota_comparacion = 1 then
            --     call calcula_cuota_comparacion(  p_id_proceso, l_cod_comuna);
            -- end if;
            -- call calcula_cuota_base(             p_id_proceso, l_cod_comuna);
            -- call calcula_cuota_sin_alza_gradual( p_id_proceso, l_cod_comuna);
            -- call calcula_cuota_adicional(        p_id_proceso, l_cod_comuna);
        end if;

        -- completa informacion de predios para reportes SAS
        call registra_ah_predios_comuna(         p_id_proceso, l_id_catastro, l_cod_comuna);
        call registra_factores_predios_comuna(   p_id_proceso, l_cod_comuna);
        call registra_bien_comun_predios_comuna( p_id_proceso, l_cod_comuna);

        call cierra_tarea(p_id_proceso, l_cod_comuna, 'reav_procesa, calculo contribuciones comuna');
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    call cierra_tarea(p_id_proceso, '0', 'reav_procesa');
    commit;
end;
//

delimiter ;
