delimiter ;
drop procedure if exists crea_simulacion;

delimiter //
create procedure crea_simulacion(
    p_eac varchar(10),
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
    out p_simulacion int
) modifies sql data
begin
    declare l_simulacion int;
    
	select coalesce(max(simulacion), 0) + 1
      into p_simulacion
      from simulacion
     where eac = p_eac;

    insert into simulacion(
        eac,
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
        avaluo_cambio_tasa_anterior
    )
    values(
        p_eac,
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
        p_avaluo_cambio_tasa_anterior
    );
    
    -- TODO: replicar entradas, catastro, salidas
end;
//
delimiter ;

/*
prueba:
    call crea_simulacion(
        12,
        'P',
        'prueba',
        0.8,
        0.9,
        0.7,
        2.1,
        0.75,
        0.68,
        0.63,
        5,
        30000.05,
        10000000,
        40000000,
        @simulacion);
*/
