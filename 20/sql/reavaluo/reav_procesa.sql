-- reav_procesa: insert simulacion reavaluo

delimiter ;
drop procedure if exists reav_procesa;

delimiter //
create 
-- definer = jnavarro
procedure reav_procesa(
          p_simulacion_catastro int,
    inout p_simulacion int,
    inout p_id_simulacion int
) modifies sql data
proc_label:
begin
    declare l_id_log mediumint;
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

    if tarea_finalizada(p_id_simulacion, '0', 'reav_procesa') then
        leave proc_label;
    end if;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'reav_procesa() iniciado');
    set l_id_log = last_insert_id();
    commit;

    if p_simulacion is null then
        select coalesce(max(s.simulacion), 0) + 1
          into p_simulacion
          from simulacion s
          join eac_operacion e
                on e.eac = s.eac;
    end if;

    if p_id_simulacion is null then
        call insert_simulacion(
                p_simulacion,
                p_simulacion_catastro,
                'A', -- origen: avaluaciones
                'P', -- tipo: poblamiento
                concat('simulacion ', convert(p_simulacion, char)),
                p_id_simulacion);
        insert into log(id_simulacion, texto) values(p_id_simulacion, 'simulacion insertada');
        update log set id_simulacion = p_id_simulacion where id >= l_id_log and id_simulacion is null;
        commit;
    end if;
    
    call inicia_reinicia_tarea(p_id_simulacion, '0', 'reav_procesa');
    
    -- insert parametros (global)
    call insert_parametros(p_id_simulacion);
    commit;

    -- insert predios (por comuna, pero en ciclo propio, ya que el resto depende de predios)
    call reav_ins_predios(p_id_simulacion);
    commit;

    -- ciclo por comuna
    open l_cur_comuna;
    comuna_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        -- insert bienes comunes y lineas
        call reav_ins_bienes_comunes(p_id_simulacion, l_cod_comuna);
        call reav_ins_lineas(        p_id_simulacion, l_cod_comuna);
        commit;

        -- registra datos terreno: cod_ah, cod_excepcion_ext, factor_excepcion_ext, factor_guia_terreno_ext
        call registra_datos_linea_terreno( p_id_simulacion, l_cod_comuna);

        -- calcula factores de terreno
        call calcula_factor_altura(        p_id_simulacion, l_cod_comuna);
        -- call calcula_factor_frente_fondo(  p_id_simulacion, l_cod_comuna);
        -- call calcula_factor_superficie(    p_id_simulacion, l_cod_comuna);
        -- call calcula_avaluo_lineas_terreno(p_id_simulacion, l_cod_comuna);
        commit;
        
        /*
        call calcula_avaluo_lineas_terreno(p_id_simulacion);
        call modifica_clase_calidad(p_id_simulacion);
        call calcula_avaluo_lineas_construccion(p_id_simulacion);
        call calcula_avaluo_predios(p_id_simulacion);
        call calcula_avaluo_proyectado(p_id_simulacion);
        call calcula_factor_exencion(p_id_simulacion);
        call calcula_avaluo_exento_anterior(p_id_simulacion);
        call calcula_avaluo_exento(p_id_simulacion);
        call calcula_contribuciones2(p_id_simulacion);
        call completa_info_predios(p_id_simulacion);
        */

        commit;
    end loop;
    close l_cur_comuna;

    call finaliza_tarea(p_id_simulacion, '0', 'reav_procesa');
    commit;
end;
//

delimiter ;
