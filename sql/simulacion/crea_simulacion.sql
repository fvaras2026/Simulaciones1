delimiter ;
drop procedure if exists crea_simulacion;
drop procedure if exists crea_simulacion_particular;

delimiter //
create 
-- definer = jnavarro
procedure crea_simulacion(
    p_eac varchar(10),
    p_origen varchar(5), -- 'A' (avaluaciones), 'I' (informatica)
    p_tipo varchar(5), -- 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)'
    p_descripcion varchar(100),
    inout p_simulacion int,
    out p_id_simulacion int
) modifies sql data
begin
    if p_simulacion is null then
        select coalesce(max(simulacion), 0) + 1
          into p_simulacion
          from simulacion
         where eac = p_eac;
    end if;

    -- se agrega registro correspondiente a simulacion
    insert into simulacion(
           eac,
           origen,
           simulacion,
           tipo,
           es_final,
           descripcion,
           fecha_creacion,
           fecha_proceso,
           max_incremento_cuota_1,
           max_incremento_cuota_anual,
           factor_contribucion_adicional,
           tasa_menor,
           tasa_mayor,
           cuota_base_minima,
           ipc_desde_creacion,
           factor_pc,
           factor_linea_terreno,
           factor_linea_construccion,
           piso_ref,
           uf,
           avaluo_exento_hab_anterior,
           avaluo_cambio_tasa_anterior
    )
    select p_eac,
           p_origen,
           p_simulacion,
           p_tipo,
           0,
           p_descripcion,
           now(),
           sysdate(), -- revisar esto!
           max_incremento_cuota_1,
           max_incremento_cuota_anual,
           factor_contribucion_adicional,
           tasa_menor,
           tasa_mayor,
           cuota_base_minima,
           ipc_desde_creacion,
           factor_pc,
           factor_linea_terreno,
           factor_linea_construccion,
           piso_ref,
           uf,
           avaluo_exento_hab_anterior,
           avaluo_cambio_tasa_anterior
      from simulacion
     where id = -1;

    -- se obtiene id simulacion insertada
    set p_id_simulacion = last_insert_id();
     
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'simulacion creada');
    commit;

    -- replicacion entradas

    insert into area_homogenea(
           id_simulacion,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf)
    select p_id_simulacion,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf
      from area_homogenea
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla area_homogenea iniciada');
    commit;

    insert into grupo_comunal(
           id_simulacion,
           cod_grupo_comunal,
           factor)
    select p_id_simulacion,
           cod_grupo_comunal,
           factor
      from grupo_comunal
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla grupo_comunal iniciada');
    commit;

    insert into comuna_grupo_comunal(
           id_simulacion,
           cod_grupo_comunal,
           cod_comuna)
    select p_id_simulacion,
           cod_grupo_comunal,
           cod_comuna
      from comuna_grupo_comunal
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla comuna_grupo_comunal iniciada');
    commit;

    insert into clase(
           id_simulacion,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion)
    select p_id_simulacion,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion
      from clase
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla clase iniciada');
    commit;

    insert into calidad(
           id_simulacion,
           cod_clase,
           calidad,
           valor_uf,
           descripcion)
    select p_id_simulacion,
           cod_clase,
           calidad,
           valor_uf,
           descripcion
      from calidad
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla calidad iniciada');
    commit;

    insert into mapeo_clase_calidad(
           id_simulacion_origen,
           cod_clase_origen,
           calidad_origen,
           id_simulacion,
           cod_clase,
           calidad)
    select id_simulacion_origen,
           cod_clase_origen,
           calidad_origen,
           p_id_simulacion,
           cod_clase,
           calidad
      from mapeo_clase_calidad
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla mapeo_clase_calidad iniciada');
    commit;

    insert into calidad_linea(
           id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad)
    select p_id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad
      from calidad_linea
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla calidad_linea iniciada');
    commit;

    insert into exencion_predio(
           id_simulacion,
           rol,
           cod_exencion,
           factor_exencion)
    select p_id_simulacion,
           rol,
           cod_exencion,
           factor_exencion
      from exencion_predio
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla exencion_predio iniciada');
    commit;

    insert into sobretasa_predio(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from sobretasa_predio
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sobretasa_predio iniciada');
    commit;

    insert into factor_altura(
           id_simulacion,
           cod_comuna,
           cod_ah,
           -- cod_ubicacion,
           piso_desde,
           piso_hasta,
           factor)
    select p_id_simulacion,
           cod_comuna,
           cod_ah,
           -- cod_ubicacion,
           piso_desde,
           piso_hasta,
           factor
      from factor_altura
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_altura iniciada');
    commit;

    insert into factor_avaluo_global(
           id_simulacion,
           eac_origen,
           factor)
    select p_id_simulacion,
           eac_origen,
           factor
      from factor_avaluo_global
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_avaluo_global iniciada');
    commit;

    insert into factor_comercial(
           id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector)
    select p_id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector
      from factor_comercial
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_comercial iniciada');
    commit;

    insert into factor_frente_fondo(
           id_simulacion,
           inicio_cuo,
           fin_cuo,
           factor)
    select p_id_simulacion,
           inicio_cuo,
           fin_cuo,
           factor
      from factor_frente_fondo
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_frente_fondo iniciada');
    commit;

    insert into factor_predio_ah(
           id_simulacion,
           cod_comuna,
           cod_ah,
           manzana,
           rol,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select p_id_simulacion,
           cod_comuna,
           cod_ah,
           manzana,
           rol,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno
      from factor_predio_ah
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_predio_ah iniciada');
    commit;

    insert into factor_superficie(
           id_simulacion,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor)
    select p_id_simulacion,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor
      from factor_superficie
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_superficie iniciada');
    commit;

    insert into tasa_comuna(
           id_simulacion,
           cod_comuna,
           tasa)
    select p_id_simulacion,
           cod_comuna,
           tasa
      from tasa_comuna
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla tasa_comuna iniciada');
    commit;

    -- replicacion salidas

    insert into sim_predio(
           id_simulacion,
           rol,
           eac_base,
           tipo,
           cod_comuna,
           manzana,
           num_predio,
           cod_destino,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           cod_exencion2,
           ano_exencion2,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           avaluo_total_anterior,
           avaluo_exento_anterior,
           avaluo_global,
           hay_reavaluo,
           hay_sobretasa)
    select p_id_simulacion,
           pea.rol,
           pea.eac_base,
           pea.tipo,
           pre.cod_comuna,
           pre.manzana,
           pre.num_predio,
           pea.cod_destino,
           pea.superficie,
           pea.ano_vigencia_desde,
           pea.ano_vigencia_hasta,
           coalesce(pea.piso_maximo, 1),
           pea.cod_exencion1,
           pea.ano_exencion1,
           pea.cod_exencion2,
           pea.ano_exencion2,
           case when pea.cod_destino = 'H' then coalesce(t.tasa, sant.tasa_menor)
                                           else coalesce(t.tasa, sant.tasa_mayor)
           end,
           coalesce(t.tasa, sant.tasa_mayor),
           case when pea.cod_destino = 'H' then coalesce(t.tasa, s.tasa_menor)
                                           else coalesce(t.tasa, s.tasa_mayor)
           end,
           coalesce(t.tasa, s.tasa_mayor),
           coalesce(pea.avaluo_total_anterior, 0),
           coalesce(pea.avaluo_exento_anterior, 0),
           pea.avaluo_global,
           0, -- hay_reavaluo,
           0  -- hay_sobretasa
      from predio_eac pea
      join predio pre
            on pre.rol = pea.rol
      join simulacion sant
            on sant.eac = pea.eac_base
           and sant.es_final = 1 
      join simulacion s
            on s.id = p_id_simulacion
      left join tasa_comuna t 
            on t.id_simulacion = p_id_simulacion
           and t.cod_comuna = pre.cod_comuna 
     where pea.eac = p_eac;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_predio iniciada');
    commit;

    insert into sim_linea(
           id_simulacion,
           eac,
           rol,
           num_linea,
           tipo,
           ano_construccion,
           cod_comuna,
           cod_ah,
           cod_destino,
           cod_clase_catastro,
           calidad_catastro,
           superficie,
           numero_piso,
           frente,
           fondo_externo,
           cod_excepcion_catastro,
           factor_excepcion_catastro,
           factor_otros,
           cod_condicion,
           factor_condicion)
    select p_id_simulacion,
           lin.eac,
           lin.rol,
           lin.num_linea,
           lin.tipo,
           lin.ano_construccion,
           pre.cod_comuna,
           lin.cod_ah,
           lin.cod_destino,
           lin.cod_clase,
           lin.calidad,
           lin.superficie,
           lin.numero_piso,
           lin.frente,
           lin.fondo,
           lin.cod_excepcion,
           lin.factor_excepcion,
           lin.factor_otros,
           lin.cod_condicion,
           lin.factor_condicion
      from linea lin
      join predio pre
            on pre.rol = lin.rol
     where lin.eac = p_eac;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_linea iniciada');
    commit;

    insert into sim_participacion_bien_comun(
           id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo)
    select p_id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
      from participacion_bien_comun
     where eac = p_eac;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_participacion_bien_comun iniciada');
    commit;

    insert into sim_predio_compuesto(
           id_simulacion,
           rol_predio,
           rol_parte)
    select p_id_simulacion,
           rol_predio,
           rol_parte
      from predio_compuesto
     where eac = p_eac;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_predio_compuesto iniciada');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'crea_simulacion() finalizado');
    commit;
end;
//

create procedure crea_simulacion_particular(
    p_eac varchar(10),
    p_origen varchar(5),
    p_tipo varchar(5), -- 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)'
    p_descripcion varchar(100),
    p_tasa_menor decimal(5,3),
    p_tasa_mayor decimal(5,3),
    p_cuota_base_minima decimal(8,2),
    p_ipc_desde_creacion decimal(8,2),
    p_factor_pc decimal(9,2),
    p_factor_linea_terreno decimal(5,2),
    p_factor_linea_construccion decimal(5,2),
    p_piso_ref decimal(3,0),
    p_uf decimal(8,2),
    p_avaluo_exento_hab_anterior decimal(20,2),
    p_avaluo_cambio_tasa_anterior decimal(20,2),
    inout p_simulacion int,
    out p_id_simulacion int
) modifies sql data
begin
    declare l_simulacion int;
    
    if p_simulacion is null then
        select coalesce(max(simulacion), 0) + 1
          into p_simulacion
          from simulacion
         where eac = p_eac;
    end if;

    -- se agrega registro correspondiente a simulacion
    insert into simulacion(
        eac,
        origen,
        simulacion,
        tipo,
        es_final,
        descripcion,
        fecha_creacion,
        fecha_proceso,
        tasa_menor,
        tasa_mayor,
        cuota_base_minima,
        ipc_desde_creacion,
        factor_pc,
        factor_linea_terreno,
        factor_linea_construccion,
        piso_ref,
        uf,
        avaluo_exento_hab_anterior,
        avaluo_cambio_tasa_anterior,
        max_incremento_cuota_1,
        max_incremento_cuota_anual,
        factor_contribucion_adicional        
    )
    values(
        p_eac,
        p_origen,
        p_simulacion,
        p_tipo,
        0,
        p_descripcion,
        now(),
        sysdate(), -- revisar esto!
        p_tasa_menor,
        p_tasa_mayor,
        p_cuota_base_minima,
        p_ipc_desde_creacion,
        p_factor_pc,
        p_factor_linea_terreno,
        p_factor_linea_construccion,
        p_piso_ref,
        p_uf,
        p_avaluo_exento_hab_anterior,
        p_avaluo_cambio_tasa_anterior,
        0.25,
        0.1,
        0.00025
    );

    -- se obtiene id simulacion insertada
    set p_id_simulacion = last_insert_id();
end;
//

delimiter ;

/*
prueba:
    call crea_simulacion(
        '14',
        'P',
        'prueba',
        @simulacion);

    call crea_simulacion_particular(
        '14',             -- eac
        'I',              -- origen
        'P',              -- tipo
        'prueba',         -- descripcion
        0.8,              -- tasa menor
        0.9,              -- tasa mayor        
        0.7,              -- cuota base minima
        2.1,              -- IPC desde creacion 
        0.75,             -- factor PC
        0.68,             -- factor linea terreno
        0.63,             -- factor linea construccion
        5,                -- piso ref
        30000.05,         -- UF
        10000000,         -- avaluo exento habitacional anterior   
        40000000,         -- avaluo cambio tasa anterior
        @simulacion,
        @id_simulacion);
*/
