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
    contribucion_sobretasa,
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
    '14',
    -1,
	'P',
    0,
    'area de trabajo',
    now(),
    sysdate(), -- revisar esto!
    0.25,
    0.1,
    0.00025,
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
    40000000
);

insert into comuna(cod_comuna, nombre_comuna) values('00001','00001');
insert into comuna(cod_comuna, nombre_comuna) values('00002','00002');
insert into comuna(cod_comuna, nombre_comuna) values('00003','00003');

insert into area_homogenea(eac, cod_ah, nombre_ah, factor) values('14', '001', '001', 0.6);
insert into area_homogenea(eac, cod_ah, nombre_ah, factor) values('14', '002', '002', 0.7);

insert into comuna_area_homogenea(eac, cod_ah, cod_comuna, superficie_maxima, valor_uf) 
values('14', '001', '00001', 100, 0.2);
insert into comuna_area_homogenea(eac, cod_ah, cod_comuna, superficie_maxima, valor_uf) 
values('14', '002', '00002', 200, 0.3);
insert into comuna_area_homogenea(eac, cod_ah, cod_comuna, superficie_maxima, valor_uf) 
values('14', '002', '00003', 300, 0.4);

insert into predio(rol, cod_comuna, manzana, num_predio)
values('000010000100001', '00001', '00001', '00001');
insert into predio(rol, cod_comuna, manzana, num_predio)
values('000020000100001', '00002', '00001', '00001');
insert into predio(rol, cod_comuna, manzana, num_predio)
values('000030000100001', '00003', '00001', '00001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000010000100001', 'RI', 'H', 100, 2018, 4, 100000000, 30000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000100001', 1, 'TA', 100, '001');
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000100001', 2, 'TN', 200, '002');
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000010000100001', 3, 'CO', 300, '001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000020000100001', 'RI', 'H', 200, 2019, 3, 50000000, 25000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000020000100001', 1, 'TA', 150, '001');

insert into predio_eac(eac, eac_base, rol, tipo, cod_destino, superficie, ano_vigencia_desde, piso_maximo, avaluo_total_anterior, avaluo_exento_anterior)
values('14', '12', '000030000100001', 'RI', 'H', 300, 2020, 5, 200000000, 50000000);
insert into linea(eac, rol, num_linea, tipo, superficie, cod_ah)
values('14', '000030000100001', 1, 'TA', 250, '002');

