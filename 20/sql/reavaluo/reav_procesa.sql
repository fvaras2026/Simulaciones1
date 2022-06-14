use avaluo20;

-- reav_procesa: procesa reavaluo (sobre una base creada previamente)

delimiter ;
drop procedure if exists reav_procesa;

delimiter //
create 
-- definer = jnavarro
procedure reav_procesa(
    p_id_simulacion int
) modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    -- por ahora, para poder invocar reav_procesa
    update tarea set fin = null where id_simulacion = p_id_simulacion and tarea = 'reav_procesa';
    
    if tarea_cerrada(p_id_simulacion, '0', 'reav_procesa') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_simulacion, '0', 'reav_procesa');
    
    -- ciclo por comuna
    open l_cur_comuna;
    comuna_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        -- registra datos terreno: cod_ah, cod_excepcion_ext, factor_excepcion_ext, factor_guia_terreno_ext
        call registra_datos_linea_terreno( p_id_simulacion, l_cod_comuna);

        -- calcula factores de terreno
        call calcula_factor_altura(            p_id_simulacion, l_cod_comuna);
        call calcula_factor_frente_fondo(      p_id_simulacion, l_cod_comuna);
        call calcula_factor_superficie(        p_id_simulacion, l_cod_comuna);
        call calcula_valor_terreno(            p_id_simulacion, l_cod_comuna);
        commit;
        
        -- calcula factores de construccion
        call calcula_factor_comercial(         p_id_simulacion, l_cod_comuna);
        call calcula_factor_comunal(           p_id_simulacion, l_cod_comuna);
        call calcula_factor_condicion_especial(p_id_simulacion, l_cod_comuna);
        call calcula_factor_depreciacion(      p_id_simulacion, l_cod_comuna);
        call calcula_valor_construccion(       p_id_simulacion, l_cod_comuna);

        -- calcula avaluo predios
        call calcula_avaluo_total(             p_id_simulacion, l_cod_comuna);
        call calcula_avaluo_global(            p_id_simulacion, l_cod_comuna);
        call calcula_avaluo_bienes_comunes(    p_id_simulacion, l_cod_comuna);
        call calcula_avaluo_partes(            p_id_simulacion, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    -- calcula montos proyectados
    call calcula_avaluo_proyectado(p_id_simulacion);
    commit;

    -- ciclo por comuna
    set l_done := false;
    open l_cur_comuna;
    comuna_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        -- calcula avaluo exento predios
        call calcula_factor_exencion_comuna(     p_id_simulacion, l_cod_comuna);
        call calcula_avaluo_exento_anterior(     p_id_simulacion, l_cod_comuna);
        call calcula_avaluo_exento(              p_id_simulacion, l_cod_comuna);
        
        -- calcula contribuciones
        call calcula_cuota_comparacion(          p_id_simulacion, l_cod_comuna);
        call calcula_sobretasa(                  p_id_simulacion, l_cod_comuna);
        call insert_contribuciones(              p_id_simulacion, l_cod_comuna);

        -- completa informacion de predios para reportes SAS
        call registra_ah_predios_comuna(         p_id_simulacion, l_cod_comuna);
        call registra_factores_predios_comuna(   p_id_simulacion, l_cod_comuna);
        call registra_bien_comun_predios_comuna( p_id_simulacion, l_cod_comuna);

        commit;
    end loop;
    close l_cur_comuna;

    call cierra_tarea(p_id_simulacion, '0', 'reav_procesa');
    commit;
end;
//

delimiter ;
