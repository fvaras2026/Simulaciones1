delimiter ;
drop procedure if exists avaluo30.cat_insert;

-- TODO: eliminar, esto es temporal!
drop procedure if exists avaluo30.cat_completa_insert;

delimiter //

-- ej uso: call avaluo30.cat_insert('19', date'2025-04-22', 20251, 20251, 'catastro no agricola 22-abr-2025', null, '01101'); 
--         call avaluo30.cat_delete(3);

create 
-- definer = jnavarro 
procedure avaluo30.cat_insert(
    p_eac varchar(10),
    p_fecha_catastro datetime,
    p_moneda_original_giro decimal(5,0),
    p_moneda_simulacion decimal(5,0),
    p_exencion_plenos_derechos decimal(20,0), -- TODO: aclarar si se entrega en moneda EAC o moneda simulacion (actual)
    p_nombre varchar(100),
    p_cod_direccion_regional varchar(5),
    p_cod_comuna varchar(5)
) modifies sql data
begin
    declare l_id_catastro int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from av30_general.comuna_proceso
      order by 1;
    declare continue handler for not found set l_done = true;

    update av30_catastro.catastro c
       set c.activo = 0
     where c.eac = p_eac
       and c.activo = 1;

    insert into av30_catastro.catastro (
           fecha_catastro,
           fecha_creacion,
           eac,
           tipo,
           nombre,
           activo)
    values(p_fecha_catastro,
           sysdate(),
           p_eac,
           'catastro',
           p_nombre,
           1);

    set l_id_catastro = last_insert_id();

    call avaluo30.crea_comuna_proceso(
        p_cod_direccion_regional,
        p_cod_comuna
    );

    start transaction;
    call avaluo30.inicia_tarea(l_id_catastro, '0', 'cat_insert');
    commit;

    start transaction;
    call avaluo30.cat_ins_predios_pais(l_id_catastro);
    call avaluo30.cat_ins_contribuciones_base(l_id_catastro, p_moneda_original_giro, p_moneda_simulacion);
    call avaluo30.cat_calcula_cuota_sag_base(l_id_catastro, p_exencion_plenos_derechos);
    commit;

    open l_cur_comuna;
    comuna_loop: loop        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        if avaluo30.tarea_cerrada(l_id_catastro, l_cod_comuna, 'cat_insert, insert comuna') then
            iterate comuna_loop;
        end if;

        start transaction;
        call avaluo30.inicia_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, insert comuna');

        call avaluo30.cat_ins_bienes_comunes(l_id_catastro, l_cod_comuna);
        call avaluo30.cat_ins_lineas(l_id_catastro, l_cod_comuna);
        call avaluo30.cat_ins_contribuciones(l_id_catastro, l_cod_comuna); -- rename: giro? cuotas?

        call avaluo30.cierra_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, insert comuna');
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    -- call cat_corrige_superficie_lineas(l_id_catastro);
    call avaluo30.cat_correcciones(l_id_catastro);
    call avaluo30.completa_superficie_predios(l_id_catastro);
    commit;

    -- TODO: llevar lo siguiente a un procedimiento
    --       que corrija lo insertado,
    --       agregar inicia_tarea / cierra_tarea
    start transaction;
    update av30_catastro.predio
       set tipo_bak = tipo,
           tipo = 'BC',
           tiene_bien_comun = 0
     where id_catastro = l_id_catastro
       and cod_destino = 'K'
       and tipo <> 'BC'
       and tiene_bien_comun = 1
       and cast(num_predio as unsigned) > 90000;
    commit;

    -- crea conjunto de recalculo de avaluo exento
    call avaluo30.cat_crea_conjunto_recalc_av_ex(l_id_catastro);

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        if avaluo30.tarea_cerrada(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna') then
            iterate comuna_loop_2;
        end if;

        start transaction;
        call avaluo30.inicia_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna');

        call avaluo30.cat_registra_superficie_terreno(     l_id_catastro, l_cod_comuna);
        call avaluo30.cat_registra_superficie_construccion(l_id_catastro, l_cod_comuna);
        call avaluo30.cat_registra_partes(                 l_id_catastro, l_cod_comuna);
        call avaluo30.cat_calcula_avaluo_exento(           l_id_catastro, l_cod_comuna);
        call avaluo30.cat_calcula_cuota_sag(               l_id_catastro, l_cod_comuna);
        call avaluo30.cat_ins_predios_terreno(             l_id_catastro, l_cod_comuna);

        -- TODO: revisar si esto aplica
        -- call avaluo30.cat_registra_tipo_sne(               l_id_catastro, l_cod_comuna);

        -- TODO: revisar si esto aplica
        -- registro de informacion para reportes (no usada en calculos)
        -- call registra_factores_predios(     l_id_catastro, l_cod_comuna);
        -- call registra_destino_predio_lineas(l_id_catastro, l_cod_comuna);
        -- call registra_ah_predios(           l_id_catastro, l_cod_comuna);

        call avaluo30.cierra_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna');
        commit;
    end loop;        
    close l_cur_comuna;

    call avaluo30.cat_calcula_piso_maximo(l_id_catastro);

    call avaluo30.cierra_tarea(l_id_catastro, '0', 'cat_insert');
    commit;
end;
//

-- TODO: eliminar, esto es temporal!
create 
procedure avaluo30.cat_completa_insert(
    l_id_catastro int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from av30_general.comuna_proceso
      where cod_comuna > '08206' -- TODO: obtener ultimo dato desde tarea!
      order by 1;
    declare continue handler for not found set l_done = true;

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        if avaluo30.tarea_cerrada(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna') then
            iterate comuna_loop_2;
        end if;

        start transaction;
        call avaluo30.inicia_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna');

        call avaluo30.cat_registra_superficie_terreno(     l_id_catastro, l_cod_comuna);
        call avaluo30.cat_registra_superficie_construccion(l_id_catastro, l_cod_comuna);
        call avaluo30.cat_registra_partes(                 l_id_catastro, l_cod_comuna);
        call avaluo30.cat_calcula_cuota_sag(               l_id_catastro, l_cod_comuna);
        call avaluo30.cat_ins_predios_ext(                 l_id_catastro, l_cod_comuna);
        -- call avaluo30.cat_registra_tipo_sne(               l_id_catastro, l_cod_comuna);

        -- registro de informacion para reportes (no usada en calculos)
        -- call registra_factores_predios(     l_id_catastro, l_cod_comuna);
        -- call registra_destino_predio_lineas(l_id_catastro, l_cod_comuna);
        -- call registra_ah_predios(           l_id_catastro, l_cod_comuna);

        call avaluo30.cierra_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna');
        commit;
    end loop;        
    close l_cur_comuna;

    start transaction;
    call avaluo30.cierra_tarea(l_id_catastro, '0', 'cat_insert');
    commit;

    update av30_catastro.predio
       set tipo_bak = tipo,
           tipo = 'BC',
           tiene_bien_comun = 0
     where id_catastro = l_id_catastro
       and cod_destino = 'K'
       and tipo <> 'BC'
       and tiene_bien_comun = 1
       and cast(num_predio as unsigned) > 90000;

    commit;

end;
//

/*
create 
-- definer = jnavarro 
procedure cat_insert(
) modifies sql data
begin
    declare l_simulacion int;
    declare l_id_proceso int;

    select coalesce(max(simulacion), 0) + 1
      into l_simulacion
      from av30_proceso.proceso;

    call cat_insert_param(l_simulacion, -1, -1, l_id_proceso);
end;
//

create 
-- definer = jnavarro 
procedure cat_insert_param(
    p_simulacion int,      -- id catastro simulacion informatica
    p_id_proceso_base int, -- id proceso base
    p_id_parametros int,   -- id parametros proceso
    inout p_id_proceso int -- id simulacion catastro (interno)
)
modifies sql data
begin
    declare l_tiempo datetime(3);
    declare l_eac varchar(5);
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by codigo;
    declare continue handler for not found set l_done = true;

    set autocommit = 0;
    
    start transaction;

    set l_tiempo = current_time(3);

    if p_id_proceso is null then
        select max(id)
          into p_id_proceso
          from av30_proceso.proceso
         where simulacion = p_simulacion
           and tipo = 'catastro';
    end if;

    if p_id_proceso is null then
        call insert_proceso(
                p_simulacion,
                null,       -- id_catastro asociado (null, el nuevo registro es el catastro)
                p_id_proceso_base,
                'C',        -- origen: catastro
                'catastro', -- tipo
                'P',        -- tipo simulacion: poblamiento
                null,       -- moneda
                concat('catastro simulacion ', convert(p_simulacion, char)),
                p_id_proceso);
    end if;

    call inicia_reinicia_tarea_en_tiempo(p_id_proceso, '0', 'cat_insert', l_tiempo);
    
    select eac
      into l_eac
      from av30_proceso.proceso
     where id = p_id_proceso;

    call registra_tasas_eac(l_eac);

    -- call insert_parametros(p_id_proceso);
    start transaction;
    call insert_parametros_1(p_id_proceso, p_id_parametros);
    commit;

    start transaction;
    call cat_ins_predios_pais(p_id_proceso);
    commit;

    start transaction;
    call insert_parametros_2(p_id_proceso, p_id_parametros);
    commit;

    open l_cur_comuna;
    comuna_loop: loop        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        if tarea_cerrada(p_id_proceso, l_cod_comuna, 'cat_insert, insert comuna') then
            iterate comuna_loop;
        end if;

        start transaction;
        call inicia_tarea(p_id_proceso, l_cod_comuna, 'cat_insert, insert comuna');

        call cat_ins_bienes_comunes(p_id_proceso, l_cod_comuna);
        call cat_ins_lineas(p_id_proceso, l_cod_comuna);
        call cat_ins_contribuciones(p_id_proceso, l_cod_comuna);

        call cierra_tarea(p_id_proceso, l_cod_comuna, 'cat_insert, insert comuna');
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    -- call cat_corrige_superficie_lineas(p_id_proceso);
    call completa_superficie_predios(p_id_proceso);
    commit;

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        if tarea_cerrada(p_id_proceso, l_cod_comuna, 'cat_insert, update comuna') then
            iterate comuna_loop_2;
        end if;

        start transaction;
        call inicia_tarea(p_id_proceso, l_cod_comuna, 'cat_insert, update comuna');

        call registra_superficie_terreno(     p_id_proceso, l_cod_comuna);
        call registra_superficie_construccion(p_id_proceso, l_cod_comuna);
        call registra_partes(                 p_id_proceso, l_cod_comuna);

        -- registro de informacion para reportes (no usada en calculos)
        -- call registra_factores_predios(     p_id_proceso, l_cod_comuna);
        -- call registra_destino_predio_lineas(p_id_proceso, l_cod_comuna);
        -- call registra_ah_predios(           p_id_proceso, l_cod_comuna);

        call cierra_tarea(p_id_proceso, l_cod_comuna, 'cat_insert, update comuna');
        commit;
    end loop;        
    close l_cur_comuna;

    start transaction;
    call cierra_tarea(p_id_proceso, '0', 'cat_insert');
    commit;
end;
//
*/

delimiter ;
