delimiter ;
drop procedure if exists avaluo30.cat_insert;
drop procedure if exists avaluo30.cat_procesa;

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
    p_nombre varchar(100)
) modifies sql data
begin
    declare l_id_catastro int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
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

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_3: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_3;
        end if;

        call avaluo30.cat_upd_predios_catastro(l_id_catastro, l_cod_comuna);    
        commit;
    end loop;        
    close l_cur_comuna;

    call avaluo30.cierra_tarea(l_id_catastro, '0', 'cat_insert');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_procesa(
    l_id_catastro int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    start transaction;
    call avaluo30.inicia_tarea(l_id_catastro, '0', 'cat_procesa');
    commit;

    start transaction;
    call avaluo30.cat_ins_predios_pais(l_id_catastro);
    call avaluo30.cat_ins_contribuciones_base(l_id_catastro, 20261, 20261);
    call avaluo30.cat_calcula_cuota_sag_base(l_id_catastro, 0);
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

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_3: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_3;
        end if;

        call avaluo30.cat_upd_predios_catastro(l_id_catastro, l_cod_comuna);    
        commit;
    end loop;        
    close l_cur_comuna;

    call avaluo30.cierra_tarea(l_id_catastro, '0', 'cat_procesa');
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
     select codigo
       from av30_general.comuna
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

delimiter ;
