-- catastro.02

-- TODO: completar insert!
insert into av30_catastro.predio (
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    rol_padre varchar(15),
    direccion varchar(100),
    propietario varchar(100),
    direccion_postal varchar(100),
    cod_comuna_postal varchar(5),
    cod_postal varchar(5),
    rut_propietario varchar(20),
    eac_base varchar(10) not null,
    tipo varchar(5) not null, -- tipo in ('BC','PA','PL','RI','RP')) comment 'BC (bien comun), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    tipo_sne varchar(5),
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    superficie decimal(12,2) not null,
    superficie_terreno decimal(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion decimal(12,2), -- suma de superficie de lineas de construccion
    superficie_partes decimal(12,2), -- suma de superficie de partes (en predios compuestos)
    volumen_construccion decimal(12,2), -- suma de volumen de lineas de construccion
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    otro varchar(4),
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    avaluo_global decimal(20,0),
    avaluo decimal(20,0),
    avaluo_exento_dw decimal(20,0),       -- avaluo exento registrado en DW
    moneda_avaluo_exento_dw decimal(5,0), -- moneda en que esta expresado el avaluo exento en DW
    avaluo_exento decimal(20,0),          -- avaluo exento estandarizado a moneda EAC
    anulacion_sobretasa varchar(5),
    tipo_abandono varchar(5),
    inicio_sobretasa decimal(5,0),
    fin_periodo decimal(5,0),
)
select
;
