delimiter ;
drop procedure if exists crea_simulacion;
drop procedure if exists crea_simulacion_particular;
drop procedure if exists inicializa_simulacion;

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

    call inicializa_simulacion(p_id_simulacion);
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'simulacion inicializada');
    commit;
end;
//

create 
-- definer = jnavarro
procedure inicializa_simulacion(
    p_id_simulacion int
) modifies sql data
begin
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

    insert into beneficio_adulto_mayor(
           id_simulacion,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa)
    select p_id_simulacion,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa
      from beneficio_adulto_mayor
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla beneficio_adulto_mayor iniciada');
    commit;

    insert into brsimsobretasa(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from brsimsobretasa
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla brsimsobretasa iniciada');
    commit;

    insert into brtmpnosne(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from brtmpnosne
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla brtmpnosne iniciada');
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

    insert into datos_linea_terreno(
           id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select p_id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno
      from datos_linea_terreno
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla datos_linea_terreno iniciada');
    commit;

    insert into dfl2(
           id_simulacion,
           rol,
           fraccion_dfl2)
    select p_id_simulacion,
           rol,
           fraccion_dfl2
      from dfl2
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla dfl2 iniciada');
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

    insert into piso_comuna(
           id_simulacion,
           cod_comuna,
           piso)
    select p_id_simulacion,
           cod_comuna,
           piso
      from piso_comuna
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla piso_comuna iniciada');
    commit;

    insert into sne(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from sne
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sne iniciada');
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
        'A',
        'P',
        'prueba',
        @simulacion,
        @id_simulacion);

    call crea_simulacion_particular(
        '14',             -- eac
        'I',              -- origen
        'P',              -- tipo
        'simulacion Inf', -- descripcion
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
