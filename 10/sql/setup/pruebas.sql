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

/*
insert into comuna(cod_comuna, nombre_comuna) values('00001','00001');
insert into comuna(cod_comuna, nombre_comuna) values('00002','00002');
insert into comuna(cod_comuna, nombre_comuna) values('00003','00003');

insert into area_homogenea(cod_comuna, cod_ah, nombre_ah, factor, superficie_maxima, valor_uf) 
values('00001', '001', '001', 0.6, 100, 0.2);
insert into area_homogenea(cod_comuna, cod_ah, nombre_ah, factor, superficie_maxima, valor_uf) 
values('00001', '002', '002', 0.5, 150, 0.5);
insert into area_homogenea(cod_comuna, cod_ah, nombre_ah, factor, superficie_maxima, valor_uf) 
values('00002', '001', '001', 0.6, 180, 0.1);
insert into area_homogenea(cod_comuna, cod_ah, nombre_ah, factor, superficie_maxima, valor_uf) 
values('00002', '002', '002', 0.7, 200, 0.3);
insert into area_homogenea(cod_comuna, cod_ah, nombre_ah, factor, superficie_maxima, valor_uf) 
values('00003', '002', '002', 0.7, 300, 0.4);

insert into factor_superficie(cod_ah, cod_comuna, superficie_desde, superficie_hasta, factor)
values('001', '00001',     0,   600, 1);
insert into factor_superficie(cod_ah, cod_comuna, superficie_desde, superficie_hasta, factor)
values('001', '00001',   601,  1200, 0.65);
insert into factor_superficie(cod_ah, cod_comuna, superficie_desde, superficie_hasta, factor)
values('001', '00001',  1201,  2000, 0.44);
insert into factor_superficie(cod_ah, cod_comuna, superficie_desde, superficie_hasta, factor)
values('001', '00001',  2001,  6000, 0.24);
insert into factor_superficie(cod_ah, cod_comuna, superficie_desde, superficie_hasta, factor)
values('001', '00001',  6001,  9000, 0.08);
insert into factor_superficie(cod_ah, cod_comuna, superficie_desde, superficie_hasta, factor)
values('001', '00001',  9001, 12000, 0.05);
insert into factor_superficie(cod_ah, cod_comuna, superficie_desde, superficie_hasta, factor)
values('001', '00001', 12001, null,  0.03);

insert into factor_altura(cod_ah, cod_comuna, piso_desde, piso_hasta, factor)
values('001', '00001', 3, 10, 0.8);
insert into factor_altura(cod_ah, cod_comuna, piso_desde, piso_hasta, factor)
values('001', '00001', 11, 15, 0.7);
insert into factor_altura(cod_ah, cod_comuna, piso_desde, piso_hasta, factor)
values('001', '00001', 16, null, 0.5);

insert into predio(rol, cod_comuna, manzana, num_predio)
values('000010000100001', '00001', '00001', '00001');
insert into predio(rol, cod_comuna, manzana, num_predio)
values('000010000100002', '00001', '00001', '00002');
insert into predio(rol, cod_comuna, manzana, num_predio)
values('000010000200001', '00001', '00002', '00001');
insert into predio(rol, cod_comuna, manzana, num_predio)
values('000010000200002', '00001', '00002', '00002');
insert into predio(rol, cod_comuna, manzana, num_predio)
values('000020000100001', '00002', '00001', '00001');
insert into predio(rol, cod_comuna, manzana, num_predio)
values('000030000100001', '00003', '00001', '00001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000010000100001', 'RI', 'H', 1000, 2018, 20, 100000000, 30000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah, cod_excepcion, factor_excepcion)
values('14', '000010000100001', 1, 'TA', 100, '001', '10', 0.6);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000100001', 2, 'CO', 200, '002');
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000100001', 3, 'CO', 300, '001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000010000100002', 'RI', 'H', 1000, 2018, 20, 100000000, 30000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah, cod_excepcion, factor_excepcion)
values('14', '000010000100002', 1, 'TA', 100, '001', '10', 0.6);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000100002', 2, 'CO', 200, '002');
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000100002', 3, 'CO', 300, '001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000010000200001', 'RI', 'H', 1000, 2018, 20, 100000000, 30000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah, cod_excepcion, factor_excepcion)
values('14', '000010000200001', 1, 'TA', 100, '001', '10', 0.6);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000200001', 2, 'CO', 200, '002');
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000200001', 3, 'CO', 300, '001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000010000200002', 'RI', 'H', 100, 2018, 20, 100000000, 30000000);
insert into linea(eac, rol, num_linea, tipo, superficie, frente, cod_ah, cod_excepcion, factor_excepcion)
values('14', '000010000200002', 1, 'TA', 100, 20, '001', '10', 0.6);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000200002', 2, 'CO', 200, '002');
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000200002', 3, 'CO', 300, '001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000020000100001', 'RI', 'H', 200, 2019, 2, 50000000, 25000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah, cod_excepcion, factor_excepcion)
values('14', '000020000100001', 1, 'TA', 150, '001', '20', 0.7);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000020000100001', 1, 'CO', 200, '002');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000030000100001', 'RI', 'H', 300, 2020, 3, 200000000, 50000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000030000100001', 1, 'TA', 250, '002');
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000030000100001', 1, 'CO', 300, '002');

insert into factor_predio_ah(cod_ah, cod_comuna, manzana, rol, cod_excepcion, factor_excepcion, factor_guia_terreno)
values('001', '00001', '00001', '000010000100001', '07', 0.35, 0.85);

insert into factor_comercial(cod_comuna, factor_guia)
values('00001', 0.5);
insert into factor_comercial(cod_comuna, manzana, factor_guia, factor_corrector)
values('00001', '00001', 0.6, 0.65);
insert into factor_comercial(rol, factor_guia, factor_corrector)
values('000010000200002', 0.2, 0.25);

insert into factor_frente_fondo(inicio_cuo, fin_cuo, factor)
values(0, 2, 0.2);
insert into factor_frente_fondo(inicio_cuo, fin_cuo, factor)
values(2, 4, 0.4);
insert into factor_frente_fondo(inicio_cuo, factor)
values(4, 0.6);
*/
