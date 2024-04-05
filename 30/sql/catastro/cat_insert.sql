use avaluo30;

delimiter ;
drop procedure if exists cat_insert;

delimiter //

-- ej uso: call cat_insert('17', date'2024-01-23', 20232, 20241, 'catastro SNE 23-ene-2024');

create 
-- definer = jnavarro 
procedure cat_insert(
    p_eac varchar(10),
    p_fecha_catastro datetime,
    p_moneda_original_giro decimal(5,0),
    p_moneda_simulacion decimal(5,0),
    p_nombre varchar(100)
) modifies sql data
begin
    declare l_id_catastro int;
    declare l_moneda_eac decimal(5,0);
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by codigo;
    declare continue handler for not found set l_done = true;

    insert into av30_catastro.catastro (
           fecha_catastro,
           fecha_creacion,
           eac,
           nombre)
    values(p_fecha_catastro,
           sysdate(),
           p_eac,
           p_nombre);

    set l_id_catastro = last_insert_id();

    start transaction;
    call inicia_tarea(l_id_catastro, '0', 'cat_insert');
    commit;

    start transaction;
    call cat_ins_predios_pais(l_id_catastro);
    call cat_ins_contribuciones_base(l_id_catastro, p_moneda_original_giro, p_moneda_simulacion);
    select e.moneda 
      into l_moneda_eac
      from av30_catastro.catastro c
      join av30_proceso.eac e
            on e.eac = c.eac
     where c.id = l_id_catastro;
    call cat_calcula_cuota_sag_base(l_id_catastro, l_moneda_eac);
    commit;

    open l_cur_comuna;
    comuna_loop: loop        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop;
        end if;

        if tarea_cerrada(l_id_catastro, l_cod_comuna, 'cat_insert, insert comuna') then
            iterate comuna_loop;
        end if;

        start transaction;
        call inicia_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, insert comuna');

        call cat_ins_bienes_comunes(l_id_catastro, l_cod_comuna);
        call cat_ins_lineas(l_id_catastro, l_cod_comuna);
        call cat_ins_contribuciones(l_id_catastro, l_cod_comuna); -- rename: giro? cuotas?

        call cierra_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, insert comuna');
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    -- call cat_corrige_superficie_lineas(l_id_catastro);
    call cat_correcciones(l_id_catastro);
    call completa_superficie_predios(l_id_catastro);
    commit;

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

        if tarea_cerrada(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna') then
            iterate comuna_loop_2;
        end if;

        start transaction;
        call inicia_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna');

        call registra_superficie_terreno(     l_id_catastro, l_cod_comuna);
        call registra_superficie_construccion(l_id_catastro, l_cod_comuna);
        call registra_partes(                 l_id_catastro, l_cod_comuna);
        call cat_calcula_cuota_sag(           l_id_catastro, l_cod_comuna);
        call cat_ins_predios_ext(             l_id_catastro, l_cod_comuna);

        -- registro de informacion para reportes (no usada en calculos)
        -- call registra_factores_predios(     l_id_catastro, l_cod_comuna);
        -- call registra_destino_predio_lineas(l_id_catastro, l_cod_comuna);
        -- call registra_ah_predios(           l_id_catastro, l_cod_comuna);

        call cierra_tarea(l_id_catastro, l_cod_comuna, 'cat_insert, update comuna');
        commit;
    end loop;        
    close l_cur_comuna;

    start transaction;
    call cierra_tarea(l_id_catastro, '0', 'cat_insert');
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

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop;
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

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop_2;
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
