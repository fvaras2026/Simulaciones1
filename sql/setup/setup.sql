/*
insert into eac(eac, serie, ano) values ('11', 'N', 2018);
insert into eac(eac, serie, ano) values ('12', 'N', 2018);
insert into eac(eac, serie, ano) values ('13', 'A', 2020);
insert into eac(eac, serie, ano) values ('14', 'N', 2022);
*/

insert into eac_base(eac, eac_base, ipc)
values('14', '11', 2.5);
insert into eac_base(eac, eac_base, ipc)
values('14', '12', 2.0);

-- insert into destino(cod_destino, descripcion) values('H', 'habitacional');

insert into simulacion(
    id,
    eac,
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
    avaluo_cambio_tasa_anterior)
values(
    -1,
    '14',
    -1,
	'P',
    0,
    'area de trabajo',
    now(),
    sysdate(), -- revisar esto!
    0.25,      -- max incremento cuota 1
    0.1,       -- max incremento cuota anual
    0.00025,   -- factor contribucion adicional
    0.8,       -- tasa menor
    0.9,       -- tasa mayor
    0.7,       -- cuota base minima
    2.1,       -- ipc desde creacion
    1.33,      -- factor pc
    0.68,      -- factor linea terreno
    0.63,      -- factor linea construccion
    5,         -- piso ref
    30000.05,  -- uf 
    10000000,  -- avaluo exento hab anterior
    40000000   -- avaluo cambio tasa anterior
);

insert into simulacion(
    eac,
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
    avaluo_cambio_tasa_anterior)
values(
    '11',
    1,
    'P',
    1,
    'simulacion definitiva',
    now(),
    sysdate(),
    0.25,
    0.1,
    0.00025,
    0.5,
    0.6,
    0.7,
    2.1,
    0.75,
    0.68,
    0.63,
    5,
    30000.05,
    10000000,
    40000000
);

insert into simulacion(
    eac,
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
    avaluo_cambio_tasa_anterior)
values(
    '12',
    1,
    'P',
    1,
    'simulacion definitiva',
    now(),
    sysdate(),
    0.25,
    0.1,
    0.00025,
    0.5,
    0.6,
    0.7,
    2.1,
    0.75,
    0.68,
    0.63,
    5,
    30000.05,
    10000000,
    40000000
);