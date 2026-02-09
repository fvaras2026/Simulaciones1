# Modelo de datos (create_tables_*.sql)

Se generó desde 21 archivos `create_tables_*.sql` en `30/ddl`.

## av30_catastro.bien_comun

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol_predio | varchar(15) | not null |
| rol_bien_comun | varchar(15) | not null |
| factor_prorrateo | decimal(8,6) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol_predio, rol_bien_comun)`

## av30_catastro.catastro

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| fecha_catastro | datetime | not null |
| fecha_creacion | datetime | not null |
| eac | varchar(10) | not null |
| activo | decimal(1,0) |  |
| nombre | varchar(100) |  |

Constraints de tabla:

- `-- EAC que se generara al simular utilizando este catastro
    tipo varchar(10)`
- `primary key (id)`

## av30_catastro.catastro_cuota

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| id_catastro | mediumint | not null |
| fecha_creacion | datetime | not null |
| moneda_original | decimal(5,0) | not null |
| activo | decimal(1,0) | not null |

Constraints de tabla:

- `-- semestre moneda recibida desde DW
    moneda decimal(5,0) not null`
- `-- semestre moneda utilizada para cuotas
    nombre varchar(100)`
- `primary key (id)`

## av30_catastro.catastro_cuota_sag

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| id_catastro | mediumint | not null |
| fecha_creacion | datetime | not null |
| moneda | decimal(5,0) | not null |
| activo | decimal(1,0) | not null |

Constraints de tabla:

- `-- moneda de cuotas SAG (parece coincidir con moneda EAC...)
    nombre varchar(100)`
- `primary key (id)`

## av30_catastro.cuota

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro_cuota | mediumint | not null |
| rol | varchar(15) | not null |
| neta | decimal(20,0) |  |
| sobretasa | decimal(20,0) |  |
| adicional | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp
    num_cuota mediumint not null`
- `-- sobretasa adicional`
- `0.025%
    total decimal(20,0)`
- `primary key (id_catastro_cuota, rol, num_cuota)`

## av30_catastro.cuota_sag

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro_cuota_sag | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_construccion | decimal(20,0) | not null |
| avaluo | decimal(20,0) | not null |
| avaluo_exento | decimal(20,0) |  |
| cuota_sin_alza_gradual | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp
    avaluo_terreno decimal(20,0) not null`
- `primary key (id_catastro_cuota_sag, rol)`

## av30_catastro.direccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |

Constraints de tabla:

- `-- rol cnp
    direccion varchar(100)`
- `primary key (rol)`

## av30_catastro.giro

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento | decimal(20,0) | not null |
| cuota_sin_alza_gradual | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp

    avaluo decimal(20,0) not null`
- `primary key (id_catastro, rol)`

## av30_catastro.linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| cod_destino_predio | varchar(5) |  |
| cod_destino | varchar(5) |  |
| superficie | decimal(11,2) |  |
| cod_exencion | varchar(5) |  |
| cod_clase | varchar(5) |  |
| numero_piso | decimal(3,0) |  |
| sector_bak | varchar(3) |  |
| frente | decimal(8,2) |  |
| fondo_ext | decimal(9,0) |  |
| cod_excepcion | varchar(5) |  |
| factor_ah | decimal(5,2) |  |
| factor_corrector_terreno | decimal(5,2) |  |
| factor_excepcion | decimal(5,2) |  |
| factor_frente_fondo | decimal(5,2) |  |
| factor_guia_terreno | decimal(5,2) |  |
| factor_superficie | decimal(5,2) |  |
| factor_condicion | decimal(5,2) |  |
| factor_corrector_comercial | decimal(6,2) |  |
| factor_depreciacion | decimal(6,3) |  |
| factor_guia_comercial | decimal(6,2) |  |
| factor_otros | decimal(6,2) |  |
| avaluo | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp
    tipo varchar(5) not null comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)'`
- `-- datos linea construccion    
    ano_construccion decimal(4,0)`
- `-- usado tambien por lineas de suelo
    cod_clase_bak varchar(5)`
- `-- respaldo antes de modificacion
    calidad decimal(2,0)`
- `-- parece no estar usandose
    cod_condicion varchar(5)`
- `-- datos linea suelo
    sector varchar(3)`
- `-- sector antes de modificacion
    -- cod_clase varchar(5)`
- `-- definido para linea construcion

    -- datos linea terreno
    cod_ah varchar(6)`
- `-- factores terreno
    factor_altura decimal(5,2)`
- `-- factores suelo
    factor_rebaja_camino decimal(5,2)`
- `-- factores construccion
    factor_comuna decimal(5,2)`
- `primary key (id_catastro, rol, tipo, num_linea)`

## av30_catastro.muestra

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_catastro.predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| direccion | varchar(100) |  |
| propietario | varchar(100) |  |
| direccion_postal | varchar(100) |  |
| cod_comuna_postal | varchar(5) |  |
| cod_postal | varchar(5) |  |
| rut_propietario | varchar(20) |  |
| eac_base | varchar(10) | not null |
| tipo | varchar(5) | not null |

Constraints de tabla:

- `-- rol cnp
    cod_comuna varchar(5) not null`
- `-- comuna actual
    manzana varchar(5) not null`
- `-- manzana actual
    num_predio varchar(5) not null`
- `-- predio actual
    rol_padre varchar(15)`
- `-- tipo in ('BC','PA','PL','RI','RP')`

Opciones/engine:

- `comment 'BC (bien comun), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    tipo_bak varchar(5),
    tipo_sne varchar(5),
    tipo_camino varchar(5),
    distancia_a_camino decimal(10,2),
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

    /* no corresponde a catastro, factor exencion elegido depende de EAC, por vencimiento
    cod_exencion varchar(5),
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6)
    */

    -- datos de avaluo para catastro
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    avaluo_global decimal(20,0),
    avaluo_agroindustrial decimal(20,0),
    avaluo_casa_patronal decimal(20,0),
    avaluo_obras_complementarias decimal(20,0),
    avaluo_redondeo decimal(20,0),
    avaluo decimal(20,0),
    avaluo_exento_dw decimal(20,0),       -- avaluo exento registrado en DW
    moneda_avaluo_exento_dw decimal(5,0), -- moneda en que esta expresado el avaluo exento en DW
    avaluo_exento decimal(20,0),          -- avaluo exento estandarizado a moneda EAC

    anulacion_sobretasa varchar(5),
    tipo_abandono varchar(5),
    inicio_sobretasa decimal(5,0),
    fin_periodo decimal(5,0),

    eliminado decimal(1),
    fecha_eliminacion date,

    primary key (id_catastro, rol)
)`

## av30_catastro.predio_avaluo_ajust

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| (sin columnas detectadas) |  |  |

Constraints de tabla:

- `create table av30_catastro.cuota_sag (
    id_catastro_cuota_sag mediumint not null,
    rol varchar(15) not null, -- rol cnp
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0),
    cuota_sin_alza_gradual decimal(20,0),
    primary key (id_catastro_cuota_sag, rol)
);

-- -----------------------------------------------------------------------------
-- 3. tabla catastro_cuotas y tablas hijas

create table av30_catastro.catastro_cuota (
    id mediumint not null auto_increment,
    id_catastro mediumint not null,
    fecha_creacion datetime not null,
    moneda_original decimal(5,0) not null, -- semestre moneda recibida desde DW
    moneda decimal(5,0) not null,          -- semestre moneda utilizada para cuotas
    nombre varchar(100),
    activo decimal(1,0) not null,
    primary key (id)
);

create table av30_catastro.cuota (
    id_catastro_cuota mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    num_cuota mediumint not null,
    neta decimal(20,0),
    sobretasa decimal(20,0),
    adicional decimal(20,0),         -- sobretasa adicional, 0.025%
    total decimal(20,0),
    primary key (id_catastro_cuota, rol, num_cuota)
);

-- -----------------------------------------------------------------------------
-- 4. otras tablas`
- `no dependen del catastro

create table av30_catastro.direccion (
    rol varchar(15) not null, -- rol cnp
    direccion varchar(100),
    primary key (rol)
);

create table av30_catastro.propietario (
    rol varchar(15) not null, -- rol cnp
    propietario varchar(100),
    primary key (rol)
);

create table av30_catastro.muestra (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    primary key (id_catastro, rol)
);

-- foreign keys
alter table av30_catastro.predio
    add foreign key (id_catastro)
        references av30_catastro.catastro (id)
        on delete cascade;
alter table av30_catastro.bien_comun
    add foreign key (id_catastro, rol_predio)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;
alter table av30_catastro.bien_comun
    add foreign key (id_catastro, rol_bien_comun)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade`

## av30_catastro.predio_exencion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| cod_exencion | varchar(5) |  |
| ano_exencion | decimal(4,0) |  |
| factor_exencion | decimal(10,6) |  |

Constraints de tabla:

- `-- rol cnp
    numero mediumint not null`
- `primary key (id_catastro, rol, numero)`

## av30_catastro.propietario

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |

Constraints de tabla:

- `-- rol cnp
    propietario varchar(100)`
- `primary key (rol)`

## av30_catastro_ext.bien_comun

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(1) |  |

Constraints de tabla:

- `-- A/B`
- `A: ninguna unidad tiene terreno propio`
- `B: alguna unidad tiene terreno propio
    clase varchar(1)`
- `-- C/E: C (casa): tipo B`
- `o tipo A sin lineas de construccion en piso 3 o superior; E (edificio): tipo A con alguna linea de construccion en piso 3+
    primary key (id_catastro, rol)`

## av30_catastro_ext.dif_factor_altura

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| tipo_predio | varchar(5) | not null |
| tiene_bien_comun | decimal(1) |  |
| tipo_predio_ab | varchar(1) |  |
| tipo_predio_ce | varchar(1) |  |
| rol_bc_asociado | varchar(15) |  |
| piso_maximo_catastro | decimal(3) |  |
| piso_maximo_calculado | decimal(3) |  |
| factor_altura_catastro | decimal(5,2) |  |
| factor_altura_calculado | decimal(5,2) |  |

Constraints de tabla:

- `primary key (id_catastro, rol, num_linea)`

## av30_catastro_ext.filtro_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_catastro_ext.piso_maximo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| tiene_bien_comun | decimal(1) |  |
| num_lineas_terreno | int | not null |
| piso_maximo_propio | decimal(3,0) |  |
| piso_maximo_bc | decimal(3,0) |  |

Constraints de tabla:

- `piso_maximo decimal(3,0) as (case when num_lineas_terreno > 0 
                                     then coalesce(piso_maximo_propio, 0) 
                                     else greatest(coalesce(piso_maximo_propio, 0), coalesce(piso_maximo_bc, 0)) 
                                 end)`
- `primary key (id_catastro, rol)`

## av30_catastro_ext.piso_maximo_omision

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| num_lineas_construccion | int |  |
| num_bienes_comunes | int |  |
| num_partes | int |  |

Constraints de tabla:

- `-- rol cnp
    -- datos para SAS
    sector varchar(3)`
- `-- deberia pasar a predio_terreno?
    cod_clase varchar(5)`
- `-- deberia pasar a predio_terreno?
    num_lineas_terreno int`
- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_avaluo_exento

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento_linea | decimal(20,0) |  |
| avaluo_exento_comuna | decimal(20,0) |  |
| avaluo_exento_destino | decimal(20,0) |  |
| avaluo_exento_factor | decimal(20,0) |  |
| avaluo_exento_partes | decimal(20,0) |  |
| avaluo_exento_plenos_derechos | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp
    avaluo_exento decimal(20,0) not null`
- `tipo_avaluo_exento varchar(5) as (
        case avaluo_exento
             when avaluo_exento_linea           then 'LINEA'
             when avaluo_exento_comuna          then 'COMNA'
             when avaluo_exento_destino         then 'DESTN'
             when avaluo_exento_factor          then 'FACTR'
             when avaluo_exento_partes          then 'PARTE'
             when avaluo_exento_plenos_derechos then 'PLEDE'
             else ''
        end)`
- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_avaluo_exento_recalc

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_exencion_destino

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo | decimal(20,0) | not null |
| cod_destino | varchar(5) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol, cod_destino)`

## av30_catastro_ext.predio_exencion_factor

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo | decimal(20,0) | not null |
| cod_exencion | varchar(5) | not null |
| ano_exencion | decimal(4,0) |  |
| factor_exencion | decimal(10,6) | not null |
| fraccion_dfl2 | decimal(5,4) |  |
| factor_dfl2_500 | decimal(10,8) |  |
| avaluo_exento | decimal(20,0) |  |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_exencion_factor_dfl2_500

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| factor | decimal(10,8) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_exencion_factores

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| cod_exencion | varchar(5) | not null |
| ano_exencion | decimal(4,0) |  |
| factor_exencion | decimal(10,6) |  |
| fraccion_dfl2 | decimal(5,4) |  |
| factor_dfl2_500 | decimal(10,8) |  |
| avaluo_exento | decimal(20,0) |  |

## av30_catastro_ext.predio_exencion_linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_exencion_lineas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| num_linea | decimal(4,0) | not null |
| avaluo | decimal(20,0) | not null |
| cod_exencion | varchar(5) | not null |
| factor_exencion | decimal(10,6) |  |
| avaluo_exento | decimal(20,0) as (factor_exencion * avaluo) |  |

Constraints de tabla:

- `primary key (id_catastro, rol, tipo, num_linea)`

## av30_catastro_ext.predio_exencion_partes

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_exencion_plena

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_factor

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| cod_factor | varchar(5) | not null |
| factor_calc | decimal(6,3) |  |
| factor_ext | decimal(6,3) |  |
| factor | decimal(6,3) as (coalesce(factor_ext, factor_calc)) |  |

Constraints de tabla:

- `primary key (id_catastro, rol, cod_factor)`

## av30_catastro_ext.predio_linea_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| rol_asociado | varchar(15) | not null |
| tipo_rol_asociado | varchar(5) | not null |
| num_linea | decimal(4,0) | not null |
| superficie | decimal(11,2) | not null |

Constraints de tabla:

- `primary key (id_catastro, rol, rol_asociado, num_linea)`

## av30_catastro_ext.predio_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea_superficie_maxima | int | not null |
| superficie | decimal(11,2) | not null |

Constraints de tabla:

- `-- rol cnp
    -- datos para SAS
    rol_superficie_maxima varchar(15) not null`
- `primary key (id_catastro, rol)`

## av30_catastro_ext.predio_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| cod_ah | varchar(6) |  |
| de | parte |  |
| factor_ah | decimal(5,2) |  |
| factor_altura | decimal(5,2) |  |
| factor_corrector_terreno | decimal(5,2) |  |
| factor_excepcion | decimal(4,2) |  |
| factor_frente_fondo | decimal(5,2) |  |
| factor_guia_terreno | decimal(5,2) |  |
| factor_rebaja_camino | decimal(5,2) |  |
| factor_superficie | decimal(5,2) |  |

Constraints de tabla:

- `-- rol cnp
    -- datos para SAS
    num_linea_min int`
- `-- ah de linea de terreno`
- `o de bien comun
    cod_excepcion varchar(5)`
- `primary key (id_catastro, rol)`

## av30_catastro_ext.unidades_bc

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_catastro_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_catastro | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| num_unidades | int | not null |

Constraints de tabla:

- `primary key (id_catastro, rol)`

## av30_factor_pisos.optimizacion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_factor_pisos.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| id_conjunto_predios | mediumint | not null |
| num_iteraciones | int | not null |
| descripcion | varchar(100) |  |
| inicio | datetime(3) | default current_timestamp(3) |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |

Constraints de tabla:

- `foreign key fk_opti_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade`
- `primary key (id)`

## av30_factor_pisos.optimizacion_num_pisos

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_factor_pisos.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| id_optimizacion | int | not null |
| id_conjunto_predios | mediumint | not null |
| num_pisos | int | not null |
| num_predios | int |  |
| num_lineas_calidad1 | int |  |
| num_lineas_calidad2 | int |  |
| num_lineas_calidad3 | int |  |
| num_lineas_calidad4 | int |  |
| num_lineas_calidad5 | int |  |
| inicio | datetime(3) | default current_timestamp(3) |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |

Constraints de tabla:

- `foreign key fk_opnp_opti(id_optimizacion) 
        references av30_factor_pisos.optimizacion(id)
        on delete cascade`
- `foreign key fk_opnp_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade`
- `primary key (id)`

## av30_factor_pisos.optimizacion_param

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_factor_pisos.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| iteracion | int | not null |
| factor1 | decimal(5,2) | not null |
| factor2 | decimal(5,2) | not null |
| factor3 | decimal(5,2) | not null |
| factor4 | decimal(5,2) | not null |
| factor5 | decimal(5,2) | not null |
| num_predios_avaluo_ok | int |  |
| es_optimo | decimal(1) |  |
| inicio | datetime(3) | default current_timestamp(3) |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |

Constraints de tabla:

- `-- referencia a av30_simulacion.proceso`
- `-- no creamos FK para poder eliminar el proceso
                             -- manteniento optimizacion_param
    id_optimizacion_num_pisos int not null`
- `foreign key fk_oppa_opnp(id_optimizacion_num_pisos) 
        references av30_factor_pisos.optimizacion_num_pisos(id)
        on delete cascade`
- `primary key (id_proceso)`

## av30_factor_pisos.optimizacion_param_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_factor_pisos.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| rol | varchar(15) | not null |
| avaluo_muestra | decimal(20,4) |  |
| avaluo_simulacion | decimal(20,4) |  |
| diferencia_avaluo | decimal(20,4) as (avaluo_simulacion - 0.6 * avaluo_muestra) |  |

Constraints de tabla:

- `foreign key fk_oppp_oppa(id_proceso) 
        references av30_factor_pisos.optimizacion_param(id_proceso)
        on delete cascade`
- `primary key (id_proceso, rol)`

## av30_factor_pisos.predio_descartado

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_factor_pisos.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |

Constraints de tabla:

- `primary key (rol)`

## av30_general.cambio_moneda

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| moneda1 | decimal(5,0) | not null |
| moneda1_nombre | varchar(6) as (concat(cast((moneda1 div 10) as char(4)), '/', cast((moneda1 mod 10) as char(1)))) |  |
| moneda2 | decimal(5,0) | not null |
| moneda2_nombre | varchar(6) as (concat(cast((moneda2 div 10) as char(4)), '/', cast((moneda2 mod 10) as char(1)))) |  |
| factor_actualizacion | decimal(7,6) | not null |

Constraints de tabla:

- `primary key (moneda1, moneda2)`

## av30_general.caso_excepcional

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(500) | not null |
| factor | decimal(4,2) | not null |
| usa_factor_reportado | decimal(1,0) |  |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.clase_definicion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_clase | varchar(5) | not null |
| descripcion | varchar(100) | not null |
| unidad | varchar(2) | not null check (unidad in ('m2','m3')) |

Constraints de tabla:

- `tipo varchar(4) not null check (tipo in ('GALP','OBCI','OBCO','COTR')) 
         comment 'GALP (galpones), OBCI (obras civiles), OBCO (obras complementarias), COTR (construcciones tradicionales)'`
- `primary key (cod_clase)`

## av30_general.comuna

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(100) | not null |
| cod_direccion_regional | varchar(5) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.comuna_proceso

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_comuna | varchar(5) | not null |

Constraints de tabla:

- `primary key (cod_comuna)`

## av30_general.condicion_construccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(50) |  |
| factor | decimal(4,2) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.destino

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(100) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.direccion_regional

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(100) | not null |
| orden | decimal(2) |  |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.exencion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(50) | null |
| factor | decimal(4,2) | not null |
| exencion_dfl2 | decimal(1,0) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.exencion_lineas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(50) | null |
| factor | decimal(4,2) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.rol_cambio_comuna

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol_cnp | varchar(15) | not null |
| cod_comuna_cnp | varchar(5) | not null |
| manzana_cnp | varchar(5) | not null |
| num_predio_cnp | varchar(5) | not null |
| rol_actual | varchar(15) | not null |
| cod_comuna_actual | varchar(5) | not null |
| manzana_actual | varchar(5) | not null |
| num_predio_actual | varchar(5) | not null |

Constraints de tabla:

- `primary key (rol_cnp)`

## av30_general.tipo_camino

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(100) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_general.tipo_carta

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| serie | varchar(1) | not null |
| es_futuro | decimal(1,0) | not null |
| es_afecto_simulacion | decimal(1,0) | not null |
| es_afecto_vigente | decimal(1,0) |  |
| alza_gradual_simulacion | decimal(1,0) |  |
| tipo_carta | varchar(2) | not null |

Constraints de tabla:

- `unique (serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion)`

## av30_general.uf

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_general.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| semestre | decimal(5,0) | not null |
| fecha | date |  |
| valor | decimal(10,2) | not null |

Constraints de tabla:

- `primary key (semestre)`

## av30_muestras.destinos_predios

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_muestras.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| rol_actual | varchar(15) | not null |
| eac | varchar(5) | not null |
| cod_destino | varchar(1) |  |

Constraints de tabla:

- `primary key(rol)`

## av30_muestras.muestra

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_muestras.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | varchar(20) | not null |
| eac | varchar(5) | not null |
| tipo | varchar(20) | not null |
| serie | varchar(20) | not null |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| manzana | varchar(5) | not null |
| predio | varchar(5) | not null |
| rol | varchar(15) as (concat(cod_comuna, manzana, predio)) |  |
| ano | varchar(4) | not null |
| fecha | date | not null |
| valor_unitario | decimal(20,6) | not null |

Constraints de tabla:

- `-- por ahora agrego columna 'valor' para integrar reavaluo con muestras`
- `pendiente integrar bien!
    valor decimal(20,6)`
- `primary key (id)`

## av30_muestras.muestra

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_muestras.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| tipo_muestra | varchar(5) |  |
| valor | decimal(20,6) | not null |

Constraints de tabla:

- `primary key (rol)`

## av30_muestras.muestra_stg

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_muestras.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | varchar(20) | not null |
| eac | varchar(5) | not null |
| tipo | varchar(20) | not null |
| estado | varchar(5) | not null |
| serie | varchar(20) | not null |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| manzana | varchar(5) | not null |
| predio | varchar(5) | not null |
| ano | varchar(4) | not null |
| fecha | varchar(20) | not null |
| MUE_SUPERFICIE_UV_RECAL | */ |  |

Constraints de tabla:

- `valor_unitario decimal(25,10) not null
    /*
    MUE_MUESTRA_ID`
- `EACE_CODIGO`
- `MUE_TIPO_MUESTRA`
- `MUE_ESTADO`
- `MUE_INICIO_VIGENCIA`
- `MUE_FIN_VIGENCIA`
- `MUE_ULTIMA_MODIF`
- `MUE_SERIE`
- `MUE_VALOR_UNITARIO`
- `MUE_VALOR_UNIT_RECAL`
- `MUE_EXISTE_BC`
- `MUE_COMUNA`
- `MUE_MANZANA`
- `MUE_PREDIO`
- `MUE_AH_CODIGO`
- `MUE_ULT_EAC_APLIC`
- `MUE_ANIO_MUESTRA`
- `MUE_ROL_BC_VIGENTE`
- `MUE_SECTOR`
- `MUE_FACTOR_PRORRATEO`
- `MUE_FACTOR_PRORRATEO_RECALC`
- `MUE_SUP_INDIVIDUAL`
- `MUE_SUMA_PRORRATEO`
- `MUE_SUP_BC`
- `MUE_COEF_GUIA_MANTENEDOR`
- `MUE_COEF_GUIA_CATASTRO`
- `MUE_CANT_LINEAS_TERRENO`
- `MUE_COEF_CORRECTOR_SUPERFICIE`
- `MUE_COEF_CORRECTOR_ALTURA`
- `MUE_AJUSTE_EXCEPCIONAL`
- `MUE_FACTOR_AJUSTE_EXCEPCIONAL`
- `MUE_COEF_AJUSTE_DIST_TCAMINO`
- `MUE_RANGO_MIN_SUP`
- `MUE_RANGO_MAX_SUP`
- `MUE_AJUSTE_IMP_COMUNAL`
- `MUE_MONTO_TOTAL_MUESTRA_UF`
- `MUE_NUMERO_PISOS`
- `MUE_REL_MONTO_TOTAL_MUESTRA`
- `MUE_VALOR_UNIT_TERRENO_HOMO`
- `MUE_PROMEDIO_MUESTRAS`
- `MUE_COEF_CORRECTOR_FTE_FONDO`
- `MUE_VALOR_UNIT_TERRENO_HOMOREC`
- `MUE_VALOR_TOTAL_HOMOLOG`
- `MUE_NIVEL_DENSINFICACION`
- `MUE_SUP_IND_PRO_CALCULADA`
- `MUE_SUP_IND_PRO`
- `MUE_ESTADO_PROP`
- `MUE_JUSTIFICACION_ESTADO`
- `MUE_IND_PRINCIPAL`
- `MUE_FECHA_MUESTRA`
- `MUE_CANT_LINEAS_TERRENO_PREDIO`
- `MUE_AVALUO_CONST_UV_CAT`
- `MUE_SUPERFICIE_UV_CAT`
- `MUE_AVALUO_CONST_UV_RECAL`

## av30_muestras.valor_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_muestras.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| valor | decimal(20,4) | not null |

Constraints de tabla:

- `primary key (cod_comuna, cod_ah)`

## av30_param_construccion.calidad

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_clase | varchar(5) | not null |
| calidad | decimal(2,0) | not null |
| valor_uf | decimal(10,4) |  |
| valor_pesos | decimal(20,0) |  |
| descripcion | varchar(100) |  |

Constraints de tabla:

- `primary key (id_proceso, cod_clase, calidad)`

## av30_param_construccion.calidad_linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_comuna | varchar(5) |  |
| manzana | varchar(5) |  |
| rol | varchar(15) |  |
| num_linea | decimal(4,0) |  |
| calidad | decimal(2,0) | not null |
| _manzana | varchar(5) as (coalesce(manzana, '_')) |  |
| _rol | varchar(15) as (coalesce(rol, '_')) |  |
| _num_linea | decimal(4,0) as (coalesce(num_linea, -1)) |  |

Constraints de tabla:

- `-- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_'))`
- `unique (id_proceso, _cod_comuna, _manzana, _rol, _num_linea)`

## av30_param_construccion.cambio_clase_calidad

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac_origen | varchar(10) | not null |
| cod_clase_origen | varchar(5) | not null |
| calidad_origen | decimal(2,0) | not null |
| id_proceso | mediumint | not null default -1 |
| cod_clase | varchar(5) | not null |
| calidad | decimal(2,0) | not null |

Constraints de tabla:

- `primary key (eac_origen, cod_clase_origen, calidad_origen, id_proceso)`

## av30_param_construccion.clase_construccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_clase | varchar(5) | not null |
| descripcion | varchar(100) | not null |

Constraints de tabla:

- `primary key (cod_clase)`

## av30_param_construccion.clase_construccion_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_clase | varchar(5) | not null |
| cod_clase_ml | varchar(2) | not null |

Constraints de tabla:

- `primary key (cod_clase)`

## av30_param_construccion.coef_construccion_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| clase | varchar(5) | not null |
| cls_calidad_dummy | decimal(20,15) | not null |
| cls_dest_bodega_habitacional | decimal(20,15) | not null |
| cls_dest_comercio | decimal(20,15) | not null |
| cls_dest_equipamiento | decimal(20,15) | not null |
| cls_dest_estacionamiento | decimal(20,15) | not null |
| cls_dest_habitacional | decimal(20,15) | not null |
| cls_dest_oficina | decimal(20,15) | not null |
| cls_dest_otros | decimal(20,15) | not null |
| cls_dest_productivo | decimal(20,15) | not null |
| cls_zona_austral | decimal(20,15) | not null |
| cls_zona_centro | decimal(20,15) | not null |
| cls_zona_norte | decimal(20,15) | not null |
| cls_zona_sur | decimal(20,15) | not null |
| cls_cons_0_1979 | decimal(20,15) | not null |
| cls_cons_1980_1999 | decimal(20,15) | not null |
| cls_cons_2000_2009 | decimal(20,15) | not null |
| cls_cons_2010_ | decimal(20,15) | not null |
| cls_num_pisos | decimal(20,15) | not null |
| cls_unidades_en_bc | decimal(20,15) | not null |
| avl_calidad | decimal(20,15) | not null |
| avl_mtrl_acero | decimal(20,15) | not null |
| avl_mtrl_adobe | decimal(20,15) | not null |
| avl_mtrl_albanileria | decimal(20,15) | not null |
| avl_mtrl_hormigon | decimal(20,15) | not null |
| avl_mtrl_madera | decimal(20,15) | not null |
| avl_mtrl_prefabricado | decimal(20,15) | not null |
| avl_num_pisos | decimal(20,15) | not null |
| avl_unidades_en_bc | decimal(20,15) | not null |

Constraints de tabla:

- `-- coeficientes para calculo de probabilidad de pertenencia a clase
    cls_calidad decimal(20,15) not null`
- `-- coeficientes de avaluo
    avl_intercepto decimal(20,15) not null`
- `primary key (id_param, clase)`

## av30_param_construccion.destino_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_destino | varchar(5) | not null |
| cod_destino_ml | varchar(2) | not null |

Constraints de tabla:

- `primary key (cod_destino)`

## av30_param_construccion.factor_clase_construccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_clase | varchar(5) |  |
| nombre | varchar(100) |  |
| factor | decimal(5,2) |  |

Constraints de tabla:

- `primary key (id_proceso, codigo)`

## av30_param_construccion.factor_comercial

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_comuna | varchar(5) |  |
| manzana | varchar(5) |  |
| rol | varchar(15) |  |
| num_linea | decimal(4,0) |  |
| factor_guia | decimal(5,2) |  |
| factor_corrector | decimal(5,2) |  |
| _manzana | varchar(5) as (coalesce(manzana, '_')) |  |
| _rol | varchar(15) as (coalesce(rol, '_')) |  |
| _num_linea | decimal(4,0) as (coalesce(num_linea, -1)) |  |

Constraints de tabla:

- `-- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_'))`
- `unique (id_proceso, _cod_comuna, _manzana, _rol, _num_linea)`

## av30_param_construccion.factor_comercial_linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| factor_guia | decimal(5,2) |  |
| factor_corrector | decimal(5,2) |  |

Constraints de tabla:

- `foreign key fk_fcli_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key(id_param, rol, num_linea)`

## av30_param_construccion.factor_comercial_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| factor_guia | decimal(5,2) |  |
| factor_corrector | decimal(5,2) |  |

Constraints de tabla:

- `foreign key fk_fcpr_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key(id_param, rol)`

## av30_param_construccion.factor_construccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_grupo_comunas | varchar(5) | not null |
| factor | decimal(5,2) | not null |

Constraints de tabla:

- `foreign key fk_fccm_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_grupo_comunas)`

## av30_param_construccion.factor_construccion_grupo_comunas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| cod_grupo_comunas | varchar(5) | not null |

Constraints de tabla:

- `foreign key fk_fcgc_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_comuna)`

## av30_param_construccion.factor_depreciacion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_clase | varchar(5) | not null |
| depreciacion | decimal(8,4) | not null |
| max_depreciacion | decimal(8,4) | not null |

Constraints de tabla:

- `foreign key fk_fdep_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_clase)`

## av30_param_construccion.factor_pisos

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_clase | varchar(5) |  |
| calidad | decimal(2,0) |  |
| piso_desde | decimal(3,0) | not null |
| piso_hasta | decimal(3,0) |  |
| factor | decimal(5,2) | not null |

Constraints de tabla:

- `foreign key fk_fcca_prmc(id_param) references av30_proceso.param_compuesto(id)`

## av30_param_construccion.grupo_comunas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_grupo_comunas | varchar(5) | not null |
| factor | decimal(5,2) | not null |

Constraints de tabla:

- `primary key (id_proceso, cod_grupo_comunas)`

## av30_param_construccion.piso_comuna

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_comuna | varchar(5) | not null |
| piso | decimal(3,0) | not null |

Constraints de tabla:

- `primary key (id_proceso, cod_comuna)`

## av30_param_construccion.sin_coef_altura

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `foreign key fk_sca_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_construccion.valor_construccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_clase | varchar(5) | not null |
| calidad | decimal(2,0) | not null |
| valor | decimal(20,4) | not null |

Constraints de tabla:

- `foreign key fk_vaco_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_clase, calidad)`

## av30_param_construccion.zona_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_construccion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_direccion_regional | varchar(5) | not null |
| cod_comuna | varchar(5) | not null |
| cod_zona_ml | varchar(2) | not null |

Constraints de tabla:

- `primary key (cod_direccion_regional, cod_comuna)`

## av30_param_giro.bam

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| contribucion_neta | decimal(20,0) | not null |
| contribucion_adicional | decimal(20,0) | not null |
| contribucion_sobretasa | decimal(20,0) | not null |

Constraints de tabla:

- `foreign key fk_bam_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_giro.beneficio_adulto_mayor

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| rol | varchar(15) | not null |
| contribucion_neta | decimal(20,0) | not null |
| contribucion_adicional | decimal(20,0) | not null |
| contribucion_sobretasa | decimal(20,0) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol)`

## av30_param_giro.comuna_exenta

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_comuna | varchar(5) | not null |

Constraints de tabla:

- `foreign key fk_coex_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_comuna)`

## av30_param_giro.sin_sobretasa

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| rol | varchar(15) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol)`

## av30_param_giro.sin_sobretasa

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `foreign key fk_ssts_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_predio.damnificado

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| estado | varchar(1) |  |

Constraints de tabla:

- `foreign key fk_damn_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_predio.dfl2

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| fraccion_dfl2 | decimal(5,4) |  |

Constraints de tabla:

- `-- TODO: revisar`
- `tal vez deberia ser not null
    foreign key fk_dfl2_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_predio.exencion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| tipo | varchar(1) | not null |
| nombre | varchar(50) | null |
| factor | decimal(4,2) | not null |
| exencion_dfl2 | decimal(1,0) | not null |

Constraints de tabla:

- `-- valores: L (linea)`
- `P (predio)
    codigo varchar(5) not null`
- `primary key (id_param, tipo, codigo)`

## av30_param_predio.sne

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| rol | varchar(15) | not null |
| ubicacion | varchar(1) |  |
| cambio_ubicacion | varchar(50) |  |
| aplica_reavaluo | varchar(2) |  |
| aplica_sobretasa | varchar(2) |  |
| avaluo | decimal(20,0) |  |
| sobretasa | decimal(20,0) |  |

Constraints de tabla:

- `primary key (id_proceso, rol)`

## av30_param_predio.sne

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| tiene_sobretasa | int | not null |

Constraints de tabla:

- `foreign key fk_sne_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_predio.tipo_sne_carta

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| tipo_sne_carta | decimal(1) | not null |

Constraints de tabla:

- `foreign key fk_tsne_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_predio.ubicacion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| rol | varchar(15) | not null |
| cod_ubicacion | varchar(5) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol)`

## av30_param_predio.ubicacion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| cod_ubicacion | varchar(5) | not null |

Constraints de tabla:

- `foreign key fk_ubic_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_suelo.clase_suelo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(100) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_param_suelo.comuna_grupo_comunas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_comuna | varchar(5) | not null |
| cod_grupo_comunas | varchar(5) | not null |

Constraints de tabla:

- `primary key (id_proceso, cod_comuna)`

## av30_param_suelo.factor_distancia_camino

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_grupo_comunas | varchar(5) |  |
| tipo_camino | varchar(5) | not null |
| distancia_desde | decimal(6,2) | not null |
| distancia_hasta | decimal(6,2) |  |
| porcentaje_rebaja | decimal(5,2) | not null |

Constraints de tabla:

- `foreign key fk_fdcm_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `unique key (id_param, cod_grupo_comunas, tipo_camino, distancia_desde)`

## av30_param_suelo.factor_distancia_camino_comuna

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| cod_grupo_comunas | varchar(5) | not null |

Constraints de tabla:

- `foreign key fk_fdcc_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_comuna)`

## av30_param_suelo.rebaja_camino

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_grupo_comunas | varchar(5) |  |
| tipo_camino | varchar(5) | not null |
| distancia_desde | decimal(6,2) | not null |
| distancia_hasta | decimal(6,2) |  |
| porcentaje_deduccion | decimal(5,2) | not null |

Constraints de tabla:

- `unique key (id_proceso, cod_grupo_comunas, tipo_camino, distancia_desde)`

## av30_param_suelo.tipo_camino

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(5) | not null |
| nombre | varchar(100) | not null |
| nombre2 | varchar(100) | not null |

Constraints de tabla:

- `primary key (codigo)`

## av30_param_suelo.tipo_camino_map

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo1 | varchar(5) | not null |
| codigo2 | varchar(5) | not null |

Constraints de tabla:

- `primary key (codigo1)`

## av30_param_suelo.valor_suelo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_suelo.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| sector | varchar(3) | not null |
| clase | varchar(5) | not null |
| valor | decimal(20,4) | not null |

Constraints de tabla:

- `foreign key fk_vasu_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_comuna, sector, clase)`

## av30_param_terreno.ah_cartografia

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) |  |
| ah_mantenedor | varchar(6) |  |
| ah_cartografia | varchar(6) |  |

## av30_param_terreno.datos_linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_comuna | varchar(5) |  |
| manzana | varchar(5) |  |
| rol | varchar(15) |  |
| cod_ah | varchar(6) |  |
| cod_excepcion | varchar(5) |  |
| factor_excepcion | decimal(4,2) |  |
| factor_guia_terreno | decimal(4,2) |  |
| _manzana | varchar(5) as (coalesce(manzana, '_')) |  |
| _rol | varchar(15) as (coalesce(rol, '_')) |  |
| _num_linea | decimal(4,0) as (coalesce(num_linea, -1)) |  |

Constraints de tabla:

- `-- rol actual (no cnp)
    num_linea decimal(4,0)`
- `-- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_'))`
- `unique (id_proceso, _cod_comuna, _manzana, _rol, _num_linea)`

## av30_param_terreno.datos_terreno_linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) |  |
| cod_ah | varchar(6) |  |
| cod_excepcion | varchar(5) |  |
| factor_excepcion | decimal(4,2) |  |
| factor_guia_terreno | decimal(4,2) |  |

Constraints de tabla:

- `foreign key fk_dtli_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol, num_linea)`

## av30_param_terreno.datos_terreno_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| cod_ah | varchar(6) |  |
| cod_excepcion | varchar(5) |  |
| factor_excepcion | decimal(4,2) |  |
| factor_guia_terreno | decimal(4,2) |  |

Constraints de tabla:

- `foreign key fk_dtpr_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_terreno.factor_ah

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_ah | varchar(6) | not null |
| factor | decimal(5,2) | not null |

Constraints de tabla:

- `primary key (id_proceso, cod_ah)`

## av30_param_terreno.factor_altura

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| piso_desde | decimal(3,0) | not null |
| piso_hasta | decimal(3,0) |  |
| factor | decimal(5,2) | not null |

Constraints de tabla:

- `foreign key fk_falt_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_comuna, cod_ah, piso_desde)`

## av30_param_terreno.factor_frente_fondo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cuociente_desde | decimal(8,3) | not null |
| cuociente_hasta | decimal(8,3) |  |
| factor | decimal(5,2) | not null |

Constraints de tabla:

- `foreign key fk_ffrf_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cuociente_desde)`

## av30_param_terreno.factor_superficie

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| superficie_desde | decimal(12) | not null |
| superficie_hasta | decimal(12) |  |
| factor | decimal(8,2) | not null |

Constraints de tabla:

- `foreign key fk_fsup_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_comuna, cod_ah, superficie_desde)`

## av30_param_terreno.frente

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| frente | decimal(8,2) | not null |

Constraints de tabla:

- `foreign key fk_frnt_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, rol)`

## av30_param_terreno.valor_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| superficie_minima | decimal(12) |  |
| superficie_maxima | decimal(12) |  |
| valor | decimal(20,4) | not null |

Constraints de tabla:

- `foreign key fk_vate_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, cod_comuna, cod_ah)`

## av30_proceso.eac

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(10) | not null |
| eac_negocio | varchar(10) | not null |
| eac_base | varchar(10) |  |
| serie | varchar(1) | not null check (serie in ('A','N')) comment 'A (agricola), N (no agricola)' |
| detalle | varchar(10) |  |
| ano | decimal(4,0) | not null |
| descripcion | varchar(100) |  |
| moneda | decimal(5,0) /* | not null */ |
| ... | procesa_solo_sne decimal(1,0) | not null default 0 |
| max_incremento_cuota_1 | decimal(3,2) |  |
| max_incremento_cuota_n | decimal(3,2) |  |

Constraints de tabla:

- `-- semestre moneda: 20231`
- `primary key (eac)`

## av30_proceso.eac_base

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| eac_base | varchar(10) | not null |
| factor_avaluo_global | decimal(9,6) | not null |
| procesar | int | not null default 1 |

Constraints de tabla:

- `primary key (id_proceso, eac_base)`

## av30_proceso.factor_avaluo_global

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_param | mediumint | not null |
| eac_base | varchar(10) | not null |
| factor_avaluo_global | decimal(9,6) | not null |

Constraints de tabla:

- `foreign key fk_favg_prmc(id_param) references av30_proceso.param_compuesto(id)`
- `primary key (id_param, eac_base)`

## av30_proceso.param_compuesto

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| nombre | varchar(50) | not null |
| fecha_creacion | datetime | not null |
| eac | varchar(10) | not null |
| id_ref | mediumint |  |
| activo | decimal(1,0) | not null default 1 |
| descripcion | varchar(100) |  |
| o | algun otro |  |

Constraints de tabla:

- `-- informacion particular para ciertos parametros
    tipo_moneda_montos varchar(5)`
- `-- '$'`
- `'UF'`
- `por el momento solo soportamos '$'
    moneda_montos decimal(5,0)`
- `-- semestre moneda`
- `si tipo_moneda_montos = '$'
    foreign key fk_pcmp_pcmp(id_ref) references av30_proceso.param_compuesto(id)`
- `primary key (id)`

## av30_proceso.param_proceso

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| nombre | varchar(100) |  |
| eac | varchar(10) | not null |
| es_simulacion0 | decimal(1,0) | not null default 0 |
| factor_terreno | decimal(6,4) | not null default 1 |
| factor_construccion | decimal(6,4) | not null default 1 |
| ano_proceso | decimal(4,0) |  |
| ano_depreciacion | decimal(4,0) |  |
| moneda_simulacion | decimal(5,0) | not null |
| ... | beneficio_casa_patronal decimal(20,0) |  |
| moneda_beneficio_casa_patronal | decimal(5,0) |  |
| moneda_exencion_plenos_derechos | decimal(5,0) |  |
| tasa_habitacional_tramo1 | decimal(5,3) |  |
| tasa_habitacional_tramo2 | decimal(5,3) |  |
| tasa_no_habitacional | decimal(5,3) |  |
| cuota_vigente_minima | decimal(8,0) |  |
| moneda_cuota_vigente_minima | decimal(5,0) |  |
| moneda_cuota_base_minima | decimal(5,0) |  |
| usa_condicion_especial_construccion | decimal(1,0) |  |
| usa_factor_altura | decimal(1,0) |  |
| usa_factor_comercial | decimal(1,0) |  |
| usa_factor_guia_terreno | decimal(1,0) |  |
| usa_valores_indicados | decimal(1,0) |  |
| min_coef_superficie | decimal(5,2) |  |
| calcula_factor_frente_fondo | decimal(1,0) | not null default 0 |
| calcula_monto_exencion | decimal(1,0) | not null default 0 |

Constraints de tabla:

- `-- semestre de la moneda a utilizar: 20231`
- `-- si null`
- `-> moneda EAC

    monto_exencion_vigente decimal(20,0)`
- `-- usado para calcular monto_exencion si este ultimo no se indica`
- `-- con crecimiento proporcional al avaluo (moneda: EAC vigente)
    monto_exencion decimal(20,0)`
- `-- si null`
- `se calcula monto de exencion con regla de crecimiento proporcional con avaluo
    moneda_monto_exencion decimal(5,0)`
- `-- si null`
- `-> moneda EAC

    monto_cambio_tasa_vigente decimal(20,0)`
- `-- usado para calcular monto_cambio_tasa si este ultimo no se indica`
- `-- con crecimiento proporcional al avaluo (moneda: EAC vigente)
    monto_cambio_tasa decimal(20,0)`
- `-- si null`
- `se calcula monto de tasa baja con regla de crecimiento proporcional con avaluo (TODO: revisar!)
    moneda_monto_cambio_tasa decimal(5,0)`
- `-- si null`
- `-> moneda EAC

    exencion_plenos_derechos decimal(20,0)`
- `-- si null`
- `-> moneda EAC

    tasa_agricola decimal(5,3)`
- `-- si null`
- `-> moneda simulacion

    cuota_base_minima decimal(8,0) not null`
- `-- si null`
- `-> moneda simulacion

    usa_datos_catastro decimal(1,0) not null default 0`
- `-- para usar valores de param`
- `aun en sim 0
    version_factor_superficie decimal(1,0)`
- `-- 0: sin factor superficie
                                                  -- 1: version con tramos
                                                  -- 2: version con calculo exponencial
    exponente_calculo_coef_superficie decimal(15,10)`
- `primary key (id)`

## av30_proceso.proceso

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| eac | varchar(10) | not null |
| id_param_proceso | mediumint | not null |
| rol | varchar(15) |  |
| cod_comuna | varchar(5) |  |
| id_conjunto_predios | mediumint |  |
| tasa | decimal(5,3) |  |
| tasa_baja | decimal(5,3) |  |
| usa_ml_construccion | decimal(1) |  |
| por | comuna |  |
| por | comuna |  |
| area | homogenea |  |
| por | comuna |  |
| area | homogenea |  |
| es_final | decimal(1,0) | not null |
| descripcion | varchar(100) | not null |
| fecha_insert | datetime | not null default (concat(curdate(), ' ', curtime())) |
| fecha_proceso | datetime | not null |
| finalizado | decimal(1,0) |  |
| eliminado | decimal(1,0) |  |
| ind_detencion | decimal(1,0) |  |
| monto_exencion_con_ipc | decimal(20,0) as (monto_exencion_base * coalesce(ipc_eac_base, 1)) |  |
| monto_exencion_con_variacion | decimal(20,0) as (monto_exencion_con_ipc * variacion_avaluo_no_futuro) |  |
| monto_exencion | decimal(20,0) as (coalesce(monto_exencion_ext, monto_exencion_con_variacion)) |  |
| monto_tasa_baja_con_ipc | decimal(20,0) as (monto_tasa_baja_base * ipc_eac_base) |  |
| monto_tasa_baja_con_variacion | decimal(20,0) as (monto_tasa_baja_con_ipc * variacion_avaluo_no_futuro) |  |
| monto_tasa_baja | decimal(20,0) as (coalesce(monto_tasa_baja_ext, monto_tasa_baja_con_variacion)) |  |

Constraints de tabla:

- `-- simulacion informatica`
- `o identificador logico interno si es de avaluaciones
    simulacion decimal(5,1) not null default -1`
- `-- parametros proceso
    id_param_factor_avaluo_global mediumint`
- `-- factores avaluo global`
- `por EAC base

    -- parametros suelo (agricola)
    id_param_factor_distancia_camino mediumint`
- `-- factor distancia camino`
- `tipo camino y distancia a camino
    id_param_valor_suelo mediumint`
- `-- valores de suelo por comuna`
- `sector y clase

    -- parametros terreno (no agricola)
    id_param_area_homogenea mediumint`
- `-- areas homogeneas
    id_param_datos_terreno_predio mediumint`
- `-- datos de terreno a nivel de predio
    id_param_datos_terreno_linea mediumint`
- `-- datos de terreno a nivel de linea
    id_param_factor_altura mediumint`
- `-- factor de altura`
- `y tramo de piso
    id_param_factor_frente_fondo mediumint`
- `-- factor frente-fondo`
- `por rango de cuociente
    id_param_factor_superficie mediumint`
- `-- factor de superficie`
- `y tramo de superficie
    id_param_frente mediumint`
- `-- frente de terreno
    id_param_valor_terreno mediumint`
- `-- valores de terreno por comuna y area homogenea

    -- parametros construccion
    id_param_coef_construccion_ml mediumint`
- `-- factor comercial`
- `a nivel de predio/linea
    id_param_factor_comercial mediumint`
- `-- factor comercial`
- `a nivel de predio/linea
    id_param_factor_construccion mediumint`
- `-- factor construccion`
- `por comuna
    id_param_factor_depreciacion mediumint`
- `-- factor depreciacion`
- `por clase de construccion
    id_param_factor_pisos mediumint`
- `-- factor pisos`
- `tramos de pisos por clase y calidad
    id_param_sin_coef_altura mediumint`
- `-- predios sin factor pisos
    id_param_valor_construccion mediumint`
- `-- valores de construccion por clase y calidad

    -- parametros predio
    id_param_damnificado mediumint`
- `-- predios damnificados
    id_param_dfl2 mediumint`
- `-- predios DFL/2
    id_param_exencion mediumint`
- `-- exenciones
    id_param_sne mediumint`
- `-- predios SNE
    id_param_tipo_sne_carta mediumint`
- `-- modificacion tipo SNE carta
    id_param_ubicacion mediumint`
- `-- cambios de ubicacion en predios

    -- parametros giro
    id_param_comuna_exenta mediumint`
- `-- comunas exentas
    id_param_tasa mediumint not null`
- `-- estructura de tasas por comuna y destino
    id_param_bam mediumint`
- `-- predios con beneficio adulto mayor
    id_param_sin_sobretasa mediumint`
- `-- predios sin sobretasa

    -- id simulacion catastro asociado
    id_catastro mediumint not null`
- `-- id simulacion avaluo`
- `en caso que se trate de una simulacion de tasas de contribuciones
    id_avaluo mediumint not null`
- `-- id test base`
- `con los resultados esperados (para procesos de tipo test)
    id_test_base mediumint`
- `-- -> av30_proceso.proceso.id
    id_test mediumint`
- `-- -> av30_proceso.test.id

    tipo varchar(50) not null`
- `/*
    -- resultados proceso
    ipc_eac_base decimal(10,6)`
- `-- columnas calculadas
    variacion_avaluo_no_futuro decimal(10,4) as (case when avaluo_vigente = 0 then 0 else avaluo_simulado / avaluo_vigente end)`
- `*/

    primary key (id)`

## av30_proceso.simulacion_sas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(10) | not null |
| simulacion | mediumint | not null |

Constraints de tabla:

- `primary key (eac, simulacion)`

## av30_proceso.tasas_eac

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(10) | not null |
| cod_destino | varchar(5) | not null |
| avaluo_desde | decimal(20,0) | not null |
| avaluo_hasta | decimal(20,0) |  |
| tasa | decimal(5,3) | not null |

Constraints de tabla:

- `primary key (eac, cod_destino, avaluo_desde)`

## av30_proceso.test

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_test.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| nombre | varchar(100) | not null |
| eac | varchar(5) | not null |
| id_padre | mediumint |  |

Constraints de tabla:

- `primary key (id)`

## av30_proceso.test_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_test.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_test | mediumint | not null |
| prueba | varchar(50) | not null |
| subprueba | varchar(50) | not null |
| rol | varchar(15) | not null |
| descripcion | varchar(100) | not null |

Constraints de tabla:

- `primary key (id_test, prueba, subprueba, rol)`

## av30_proceso.tipo_serie

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| codigo | varchar(1) | not null check (codigo in ('A','N')) comment 'A (agricola), N (no agricola)' |
| detalle | varchar(10) | not null |
| etc. | nombre varchar(100) |  |
| num_cuotas | mediumint | not null |
| procesa_terreno | decimal(1,0) | not null |
| incluye_sobretasa | decimal(1,0) | not null |
| incluye_adicional_025 | decimal(1,0) | not null |

Constraints de tabla:

- `-- completa (opcionalmente) la llave: SNE`
- `-- # cuotas semestrales
    procesa_suelo decimal(1,0) not null`
- `primary key (codigo, detalle)`

## av30_proceso.uso_coeficiente

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| coeficiente | varchar(5) | not null |
| serie | varchar(1) | not null |
| detalle | varchar(10) | not null |
| nombre_coeficiente | varchar(100) |  |
| ano_inicio | decimal(4) |  |
| ano_fin | decimal(4) |  |

Constraints de tabla:

- `primary key (coeficiente, serie, detalle)`

## av30_proceso.valor_construccion_eac

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(10) | not null |
| cod_clase | varchar(5) | not null |
| calidad | decimal(2,0) | not null |
| valor | decimal(20,4) | not null |

Constraints de tabla:

- `primary key (eac, cod_clase, calidad)`

## av30_proceso.valor_terreno_eac

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(10) | not null |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| valor | decimal(20,4) | not null |

Constraints de tabla:

- `primary key (eac, cod_comuna, cod_ah)`

## av30_simulacion.carta

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| tipo_carta | varchar(2) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol)`

## av30_simulacion.cp_conjunto_predios

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | mediumint | not null auto_increment |
| id_catastro | mediumint | not null |
| descripcion | varchar(100) |  |
| fecha_creacion | datetime | default current_timestamp |

Constraints de tabla:

- `foreign key fk_copr_ctst(id_catastro) 
        references av30_catastro.catastro(id)`
- `primary key (id)`

## av30_simulacion.cp_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_conjunto_predios | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `foreign key fk_cppr_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade`
- `primary key (id_conjunto_predios, rol)`

## av30_simulacion.cuota_base

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| avaluo_anterior | decimal(20,0) |  |
| avaluo_exento_anterior | decimal(20,0) |  |
| cuota_comparacion | decimal(20,0) |  |
| cuota_base_calc | decimal(20,0) | not null |
| cuota_base | decimal(20,0) as (case when es_futuro = 0 then cuota_base_calc else 0 end) |  |

Constraints de tabla:

- `-- valores ajustados a la moneda de giro
    id_proceso mediumint not null`
- `-- rol cnp
    es_futuro decimal(1,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.cuota_sag

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento | decimal(20,0) | not null |
| cuota_trimestral | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `cuota_semestral decimal(20,0) as (
        cuota_trimestral * 2
    )`
- `primary key (id_proceso, rol)`

## av30_simulacion.cuota_semestral

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| es_futuro | decimal(1,0) | not null |
| ano_eac | decimal(4,0) | not null |
| cuota | decimal(3,0) | not null |
| sin_alza_gradual | decimal(20,0) | not null |
| neta_calc | decimal(20,0) | not null |
| adicional_calc | decimal(20,0) | not null |
| sobretasa_calc | decimal(20,0) | not null |
| neta_bam | decimal(20,0) |  |
| adicional_bam | decimal(20,0) |  |
| sobretasa_bam | decimal(20,0) |  |
| concepto_ext | varchar(1) |  |

Constraints de tabla:

- `ano decimal(4,0) as (
        ano_eac + truncate((cuota - 1) / 2, 0))`
- `semestre decimal(1,0) as (
        mod(cuota - 1, 2) + 1)`
- `bam_aplica decimal(1,0) as (
        case
            when cuota > 1
                then 0
            when neta_bam is null and adicional_bam is null and sobretasa_bam is null 
                then 0
            when neta_calc + adicional_calc + sobretasa_calc <=
                 coalesce(neta_bam, 0) + coalesce(adicional_bam, 0) + coalesce(sobretasa_bam, 0) 
                then 0
                else 1 
        end)`
- `neta decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(neta_bam, 0) else neta_calc end)`
- `adicional decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(adicional_bam, 0) else adicional_calc end)`
- `sobretasa decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(sobretasa_bam, 0) else sobretasa_calc end)`
- `total_sin_beneficios decimal(20,0) as (
        sin_alza_gradual + adicional_calc + sobretasa_calc)`
- `total decimal(20,0) as (
        neta + adicional + sobretasa)`
- `concepto_calc varchar(1) as (
        case when bam_aplica = 1          then '4' -- adulto mayor
             when total = 0               then '0' -- cuota = 0
             when es_futuro = 1           then '1' -- sin beneficio
             when neta < sin_alza_gradual then '2' -- alza gradual
             else                              '1' -- sin beneficio
        end)`
- `concepto varchar(1) as (
        coalesce(concepto_ext, concepto_calc))`
- `alza_gradual_aplica decimal(1,0) as (
        case when concepto = '2' then 1 else 0 end)`
- `primary key (id_proceso, rol, cuota)`

## av30_simulacion.exenciones_y_tasas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |

Constraints de tabla:

- `-- valores destino habitacional
    exencion_habitacional decimal(20)`
- `-- se calcula si requerido (si no, param)`
- `crece con avaluo
    monto_cambio_tasa decimal(20)`
- `-- se calcula si requerido (si no, param)`
- `crece con avaluo
    tasa_habitacional_tramo1 decimal(5,3)`
- `-- param
    tasa_habitacional_tramo2 decimal(5,3)`
- `-- param

    -- valores destinos no habitacionales
    tasa_no_habitacional decimal(5,3)`
- `-- param

    -- valores serie agricola
    exencion_agricola decimal(20)`
- `-- param
    tasa_agricola decimal(5,3)`
- `-- param

    -- columnas necesarias para calcular aquellas que crecen con el avaluo
    avaluo_habitacional_vigente decimal(20)`
- `-- se calcula si requerido
    avaluo_habitacional_simulacion decimal(20)`
- `-- se calcula si requerido
    variacion_avaluo_habitacional decimal(5,2)`
- `-- se calcula si requerido
    exencion_habitacional_vigente decimal(20)`
- `-- parametro (TODO: despues tomar de configuracion)
    monto_cambio_tasa_vigente decimal(20)`
- `-- parametro (TODO: despues tomar de configuracion)
    foreign key fk_exta_proc(id_proceso) references av30_proceso.proceso(id)
        on delete cascade`
- `primary key (id_proceso)`

## av30_simulacion.iter_tune

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_opt.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| num_pisos | int | not null |
| id_proceso_opt_factor_pisos | int | not null |
| id_conjunto_predios | mediumint | not null |
| num_iteraciones | int | not null |
| inicio | datetime(3) |  |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |

Constraints de tabla:

- `foreign key fk_ittu_pofp(id_proceso_opt_factor_pisos) 
    foreign key fk_ittu_pofp(id_proceso_opt_factor_pisos) 
        references av30_simulacion.proceso_opt_factor_pisos(id)
        on delete cascade`
- `foreign key fk_ittu_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade`
- `primary key (id)`

## av30_simulacion.iter_tune

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| num_pisos | int | not null |
| id_proceso_opt_factor_pisos | int | not null |
| id_conjunto_predios | mediumint | not null |
| num_iteraciones | int | not null |

Constraints de tabla:

- `foreign key fk_ittu_pofp(id_proceso_opt_factor_pisos) 
        references av30_simulacion.proceso_opt_factor_pisos(id)
        on delete cascade`
- `foreign key fk_ittu_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade`
- `primary key (id)`

## av30_simulacion.iter_tune_param

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_opt.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| id_iter_tune | int | not null |
| iteracion | int | not null |
| factor1 | decimal(5,2) | not null |
| factor2 | decimal(5,2) | not null |
| factor3 | decimal(5,2) | not null |
| factor4 | decimal(5,2) | not null |
| factor5 | decimal(5,2) | not null |
| diferencia_valor_esperado | decimal(20,4) |  |
| num_predios_avaluo_cercano | int |  |
| inicio | datetime(3) |  |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |
| es_optimo | decimal(1) |  |

Constraints de tabla:

- `foreign key fk_itpa_ittu(id_iter_tune) 
        references av30_simulacion.iter_tune(id)
        on delete cascade`
- `primary key (id_proceso)`

## av30_simulacion.iter_tune_param

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| id_iter_tune | int | not null |
| iteracion | int | not null |
| factor1 | decimal(5,2) | not null |
| factor2 | decimal(5,2) | not null |
| factor3 | decimal(5,2) | not null |
| factor4 | decimal(5,2) | not null |
| factor5 | decimal(5,2) | not null |
| diferencia_valor_esperado | decimal(20,4) |  |
| num_predios_avaluo_cercano | int |  |
| es_optimo | decimal(1) |  |

Constraints de tabla:

- `foreign key fk_itpa_ittu(id_iter_tune) 
        references av30_simulacion.iter_tune(id)
        on delete cascade`
- `primary key (id_proceso)`

## av30_simulacion.iter_tune_param_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_opt.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| rol | varchar(15) | not null |
| avaluo_muestra | decimal(20,4) |  |
| avaluo_simulacion | decimal(20,4) |  |
| diferencia_avaluo | decimal(20,4) as (avaluo_simulacion - 0.6 * avaluo_muestra) |  |

Constraints de tabla:

- `foreign key fk_itpp_itpa(id_proceso) 
        references av30_simulacion.iter_tune_param(id_proceso)
        on delete cascade`
- `primary key (id_proceso, rol)`

## av30_simulacion.iter_tune_param_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| rol | varchar(15) | not null |
| avaluo_muestra | decimal(20,4) |  |
| avaluo_simulacion | decimal(20,4) |  |
| diferencia_avaluo | decimal(20,4) as (avaluo_simulacion - 0.6 * avaluo_muestra) |  |

Constraints de tabla:

- `foreign key fk_itpp_itpa(id_proceso) 
        references av30_simulacion.iter_tune_param(id_proceso)
        on delete cascade`
- `primary key (id_proceso, rol)`

## av30_simulacion.linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| cod_excepcion | varchar(5) |  |
| factor_excepcion | decimal(4,2) |  |
| factor_guia_terreno | decimal(5,2) |  |
| factor_corrector_comercial | decimal(6,2) |  |

Constraints de tabla:

- `-- rol cnp
    tipo varchar(5) not null comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)'`
- `-- se toma desde tabla frente (frente.csv)
    frente decimal(8,2)`
- `-- se toma desde datos_linea_terreno (BRSIMDOSLINEAS.txt, BRSIMPLAPRED.txt)
    cod_ah varchar(6)`
- `-- se toma desde factor_altura (BRSIMALTURA.txt)
    factor_altura decimal(5,2)`
- `-- se toma desde factor_comercial (BRSIMCFCCOM.txt)
    factor_guia_comercial decimal(6,2)`
- `-- se toma desde comuna_grupo_comunal`
- `grupo_comunal (...)
    factor_comuna decimal(5,2)`
- `-- se toma desde condicion_construccion (...)
    factor_condicion decimal(5,2)`
- `primary key (id_proceso, rol, tipo, num_linea)`

## av30_simulacion.linea_avaluo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| num_linea | decimal(4,0) | not null |
| superficie | decimal(11,2) | not null |
| factor_actualizacion | decimal(7,6) |  |
| avaluo | decimal(20,0) | not null |

Constraints de tabla:

- `-- avaluo
    valor_unitario decimal(10,0) not null`
- `primary key (id_proceso, rol, tipo, num_linea)`

## av30_simulacion.linea_avaluo_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| num_linea | decimal(4,0) | not null |
| superficie | decimal(11,2) | not null |
| factor_actualizacion | decimal(7,6) |  |
| avaluo | decimal(20,0) | not null |

Constraints de tabla:

- `-- avaluo
    valor_unitario decimal(10,0) not null`
- `primary key (id_proceso, rol, tipo, num_linea)`

## av30_simulacion.linea_construccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| factor_condicion | decimal(5,2) |  |
| factor_corrector_comercial | decimal(6,2) |  |
| factor_depreciacion | decimal(6,3) |  |
| factor_guia_comercial | decimal(6,2) |  |
| factor_otros | decimal(6,2) |  |
| factor_pisos | decimal(6,2) |  |
| valor_unitario | decimal(20,4) | not null |

Constraints de tabla:

- `-- factores construccion
    factor_comuna decimal(5,2)`
- `primary key (id_proceso, rol, num_linea)`

## av30_simulacion.linea_construccion_calc_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4) | not null |
| clase | varchar(5) | not null |
| result_cls | decimal(20,6) | not null |
| result_avl | decimal(20,6) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol, num_linea, clase)`

## av30_simulacion.linea_construccion_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4) | not null |
| calidad_dummy | decimal(1) | not null |
| dest_bodega_habitacional | decimal(1) | not null |
| dest_comercio | decimal(1) | not null |
| dest_equipamiento | decimal(1) | not null |
| dest_estacionamiento | decimal(1) | not null |
| dest_habitacional | decimal(1) | not null |
| dest_oficina | decimal(1) | not null |
| dest_otros | decimal(1) | not null |
| dest_productivo | decimal(1) | not null |
| zona_austral | decimal(1) | not null |
| zona_centro | decimal(1) | not null |
| zona_norte | decimal(1) | not null |
| zona_sur | decimal(1) | not null |
| cons_0_1979 | decimal(1) | not null |
| cons_1980_1999 | decimal(1) | not null |
| cons_2000_2009 | decimal(1) | not null |
| cons_2010_ | decimal(1) | not null |
| num_pisos | decimal(4) | not null |
| unidades_en_bc | decimal(4) | not null |
| mtrl_adobe | decimal(1) | not null |
| mtrl_albanileria | decimal(1) | not null |
| mtrl_hormigon | decimal(1) | not null |
| mtrl_madera | decimal(1) | not null |
| mtrl_prefabricado | decimal(1) | not null |

Constraints de tabla:

- `-- variables para calculo de probabilidad de pertenencia a clase
    calidad decimal(2) not null`
- `-- variables para calculo de avaluo
    mtrl_acero decimal(1) not null`
- `primary key (id_proceso, rol, num_linea)`

## av30_simulacion.linea_construccion_valor_unitario_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4) | not null |
| prb_clase1 | decimal(20,19) | not null |
| prb_clase2 | decimal(20,19) | not null |
| avl_clase1 | decimal(20,6) | not null |
| avl_clase2 | decimal(20,6) | not null |
| valor_unitario | decimal(20,6) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol, num_linea)`

## av30_simulacion.linea_factor

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| num_linea | decimal(4,0) | not null |
| cod_factor | varchar(5) | not null |
| factor_calc | decimal(6,3) |  |
| factor_ext | decimal(6,3) |  |
| factor | decimal(6,3) as (coalesce(factor_ext, factor_calc)) |  |

Constraints de tabla:

- `primary key (id_proceso, rol, tipo, num_linea, cod_factor)`

## av30_simulacion.linea_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_linea.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| factor_ah | decimal(5,2) |  |
| factor_corrector_terreno | decimal(5,2) |  |
| factor_excepcion | decimal(5,2) |  |
| factor_frente_fondo | decimal(5,2) |  |
| factor_guia_terreno | decimal(5,2) |  |
| factor_superficie | decimal(5,2) |  |
| factor_rebaja_camino | decimal(5,2) |  |
| valor_unitario | decimal(20,4) | not null |

Constraints de tabla:

- `-- factores terreno
    factor_altura decimal(5,2)`
- `primary key (id_proceso, rol, num_linea)`

## av30_simulacion.muestra_usada

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| tipo_muestra | varchar(1) | not null |
| valor | decimal(20,4) | not null |

Constraints de tabla:

- `primary key (rol)`

## av30_simulacion.predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| cod_comuna | varchar(5) | not null |
| es_futuro | decimal(1,0) | not null |

Constraints de tabla:

- `-- rol cnp
    tipo varchar(5) not null`
- `-- comuna actual
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)'`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_avaluo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_lineas_terreno | decimal(20,0) | not null |
| avaluo_lineas_construccion | decimal(20,0) | not null |
| avaluo_partes_terreno | decimal(20,0) |  |
| avaluo_partes_construccion | decimal(20,0) |  |
| avaluo_bienes_comunes_terreno | decimal(20,0) |  |
| avaluo_bienes_comunes_construccion | decimal(20,0) |  |
| avaluo_bienes_comunes | decimal(20,0) |  |
| avaluo_global | decimal(20,0) |  |
| factor_avaluo_global | decimal(9,6) |  |
| avaluo_calc | decimal(20,0) | not null |
| avaluo_ext | decimal(20,0) |  |
| avaluo_terreno | decimal(20,0) as (avaluo_lineas_terreno + coalesce(avaluo_partes_terreno, 0)) |  |
| avaluo_construccion | decimal(20,0) as (avaluo_lineas_construccion + coalesce(avaluo_partes_construccion, 0)) |  |
| avaluo | decimal(20,0) as (coalesce(avaluo_ext, avaluo_calc)) |  |

Constraints de tabla:

- `-- rol cnp
    tipo varchar(5) not null`
- `-- pasa a av30_catastro.predio_ext
    -- num_lineas_suelo mediumint not null`
- `-- num_lineas_terreno mediumint not null`
- `-- num_lineas_construccion mediumint not null`
- `-- num_bienes_comunes mediumint`
- `-- num_partes mediumint`
- `avaluo_partes decimal(20,0) as (case when avaluo_partes_terreno is null and avaluo_partes_construccion is null
                                         then null
                                         else coalesce(avaluo_partes_terreno, 0) + coalesce(avaluo_partes_construccion, 0)
                                    end)`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_avaluo_bc

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo | decimal(20,0) | not null |
| avaluo_construccion | decimal(20,0) as (avaluo - avaluo_terreno) |  |

Constraints de tabla:

- `-- rol cnp
    avaluo_terreno decimal(20,0) not null`
- `-- avaluo_construccion decimal(20,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_avaluo_exento

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento_linea | decimal(20,0) |  |
| avaluo_exento_comuna | decimal(20,0) |  |
| avaluo_exento_destino | decimal(20,0) |  |
| avaluo_exento_factor | decimal(20,0) |  |
| avaluo_exento_partes | decimal(20,0) |  |
| avaluo_exento_plenos_derechos | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp
    avaluo_exento decimal(20,0) not null`
- `tipo_avaluo_exento varchar(5) as (
        case avaluo_exento
             when avaluo_exento_linea           then 'LINEA'
             when avaluo_exento_comuna          then 'COMNA'
             when avaluo_exento_destino         then 'DESTN'
             when avaluo_exento_factor          then 'FACTR'
             when avaluo_exento_partes          then 'PARTE'
             when avaluo_exento_plenos_derechos then 'PLEDE'
             else ''
        end)`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_avaluo_lineas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_terreno | decimal(20,0) | not null |
| avaluo_construccion_patronal | decimal(20,0) | not null |
| avaluo_construccion_no_patronal | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    tipo varchar(5) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_avaluo_partes

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_construccion | decimal(20,0) | not null |
| avaluo | decimal(20,0) as (avaluo_terreno + avaluo_construccion) |  |

Constraints de tabla:

- `-- rol cnp
    avaluo_terreno decimal(20,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_exencion_comuna

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| cod_comuna | varchar(5) | not null |
| cod_destino | varchar(5) |  |
| tasa | decimal(5,3) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_exencion_destino

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| cod_destino | varchar(5) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `primary key (id_proceso, rol, cod_destino)`

## av30_simulacion.predio_exencion_factor

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| cod_exencion | varchar(5) | not null |
| ano_exencion | decimal(4,0) |  |
| factor_exencion | decimal(10,6) | not null |
| fraccion_dfl2 | decimal(5,4) |  |
| factor_dfl2_500 | decimal(10,8) |  |
| avaluo_exento | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_exencion_factor_dfl2_500

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `-- rol cnp
    factor decimal(10,8) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_exencion_factores

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| ano_exencion | decimal(4,0) |  |
| factor_exencion | decimal(10,6) |  |
| fraccion_dfl2 | decimal(5,4) |  |
| factor_dfl2_500 | decimal(10,8) |  |
| avaluo_exento | decimal(20,0) |  |

Constraints de tabla:

- `-- rol cnp
    cod_exencion varchar(5) not null`

## av30_simulacion.predio_exencion_linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo_exento decimal(20,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_exencion_lineas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| avaluo | decimal(20,0) | not null |
| cod_exencion | varchar(5) | not null |
| factor_exencion | decimal(10,6) |  |

Constraints de tabla:

- `-- rol cnp
    tipo varchar(5) not null`
- `avaluo_exento decimal(20,0) as (
        factor_exencion * avaluo)`
- `primary key (id_proceso, rol, tipo, num_linea)`

## av30_simulacion.predio_exencion_partes

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_exencion_plena

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| avaluo_exento | decimal(20,0) | not null |

Constraints de tabla:

- `-- rol cnp
    avaluo decimal(20,0) not null`
- `primary key (id_proceso, rol)`

## av30_simulacion.predio_factor

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| cod_factor | varchar(5) | not null |
| factor_calc | decimal(6,3) |  |
| factor_ext | decimal(6,3) |  |
| factor | decimal(6,3) as (coalesce(factor_ext, factor_calc)) |  |

Constraints de tabla:

- `primary key (id_proceso, rol, cod_factor)`

## av30_simulacion.proceso_opt_factor_pisos

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_opt.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| descripcion | varchar(100) |  |
| id_conjunto_predios | mediumint | not null |
| inicio | datetime(3) |  |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |

Constraints de tabla:

- `foreign key fk_pofp_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade`
- `primary key (id)`

## av30_simulacion.proceso_opt_factor_pisos

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| descripcion | varchar(100) |  |
| id_conjunto_predios | mediumint | not null |

Constraints de tabla:

- `foreign key fk_pofp_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade`
- `primary key (id)`

## av30_simulacion.tasas

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_giro.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| eac | varchar(5) | not null |
| avaluo_desde | decimal(20,0) | not null |

Constraints de tabla:

- `-- EAC de la simulacion para caso general`
- `EAC(s) base para sim 0
    cod_destino varchar(5) not null`
- `-- moneda EAC (que puede diferir de moneda simulacion)
    avaluo_hasta decimal(20,0)`
- `-- moneda EAC (que puede diferir de moneda simulacion)
    tasa decimal(5,3) not null`
- `foreign key fk_tasa_proc(id_proceso) references av30_proceso.proceso(id)`
- `primary key (id_proceso, eac, cod_destino, avaluo_desde)`

## av30_simulacion_ext.predio_linea_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| rol_asociado | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| superficie | decimal(11,2) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol, rol_asociado, num_linea)`

## av30_simulacion_ext.predio_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | int |  |
| cod_ah | varchar(6) |  |
| de | parte |  |
| factor_ah | decimal(5,2) |  |
| factor_altura | decimal(5,2) |  |
| factor_corrector_terreno | decimal(5,2) |  |
| factor_excepcion | decimal(4,2) |  |
| factor_frente_fondo | decimal(5,2) |  |
| factor_guia_terreno | decimal(5,2) |  |
| factor_rebaja_camino | decimal(5,2) |  |
| factor_superficie | decimal(5,2) |  |
| factor_pisos | decimal(6,2) |  |
| valor_unitario | decimal(10,0) |  |

Constraints de tabla:

- `-- rol cnp
    -- datos para SAS
    rol_asociado varchar(15)`
- `-- ah de linea de terreno`
- `o de bien comun
    cod_excepcion varchar(5)`
- `primary key (id_proceso, rol)`

## av30_simulacion_ext.sim_resumen_predios_ppales

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| simulacion | decimal(5,1) | not null |
| descripcion | varchar(100) | not null |
| moneda_eac | decimal(5,0) | not null |
| moneda_simulacion | decimal(5,0) | not null |
| factor_terreno | decimal(5,2) | not null |
| factor_construccion | decimal(5,2) | not null |
| monto_exencion | decimal(20,0) |  |
| monto_cambio_tasa | decimal(20,0) |  |
| tasa1 | decimal(5,3) | not null |
| tasa2 | decimal(5,3) |  |
| num_predios | int | not null |
| avaluo_terreno_vig | decimal(20,0) | not null |
| avaluo_construccion_vig | decimal(20,0) | not null |
| avaluo_total_vig | decimal(20,0) | not null |
| avaluo_exento_vig | decimal(20,0) | not null |
| cuota_neta_calc_vig | decimal(20,0) | not null |
| cuota_neta_con_benef_vig | decimal(20,0) | not null |
| cuota_total_con_benef_vig | decimal(20,0) | not null |
| num_predios_afectos_vig | int | not null |
| avaluo_terreno_sim | decimal(20,0) | not null |
| avaluo_construccion_sim | decimal(20,0) | not null |
| avaluo_bc_terreno_sim | decimal(20,0) | not null |
| avaluo_bc_construccion_sim | decimal(20,0) | not null |
| avaluo_bc_sim | decimal(20,0) | not null |
| avaluo_global_sim | decimal(20,0) | not null |
| avaluo_total_sim | decimal(20,0) | not null |
| avaluo_exento_sim | decimal(20,0) | not null |
| cuota_neta_calc_sim | decimal(20,0) | not null |
| cuota_neta_con_benef_sim | decimal(20,0) | not null |
| cuota_total_con_benef_sim | decimal(20,0) | not null |
| num_predios_afectos_sim | int | not null |
| num_predios_alza_gradual_sim | int | not null |
| num_predios_afectos_vig_sim | int | not null |
| num_predios_exentos_vig_sim | int | not null |

Constraints de tabla:

- `primary key (id_proceso)`

## av30_simulacion_ext.simulacion_resumen

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_ext.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| simulacion | decimal(5,1) | not null |
| descripcion | varchar(100) | not null |
| moneda_eac | decimal(5,0) | not null |
| moneda_simulacion | decimal(5,0) | not null |
| factor_terreno | decimal(5,2) | not null |
| factor_construccion | decimal(5,2) | not null |
| tasa | decimal(5,3) | not null |
| num_predios | mediumint | not null |
| num_predios_afectos_vig | mediumint | not null |
| num_predios_afectos_sim | mediumint | not null |
| avaluo_terreno_vig | decimal(20,0) | not null |
| avaluo_construccion_vig | decimal(20,0) | not null |
| avaluo_total_vig | decimal(20,0) | not null |
| avaluo_exento_vig | decimal(20,0) | not null |
| avaluo_terreno_sim | decimal(20,0) | not null |
| avaluo_construccion_sim | decimal(20,0) | not null |
| avaluo_bc_sim | decimal(20,0) | not null |
| avaluo_total_sim | decimal(20,0) | not null |
| avaluo_exento_sim | decimal(20,0) | not null |
| cuota_comparacion | decimal(20,0) | not null |
| cuota_neta_1 | decimal(20,0) | not null |
| num_predios_alza_gradual | mediumint | not null |

Constraints de tabla:

- `primary key (id_proceso)`

## av30_stage.bien_comun

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(10) |  |
| cmn_cnp | varchar(5) |  |
| comuna | varchar(5) as (lpad(cmn_cnp, 5, '0')) |  |
| mnz_cnp | varchar(5) |  |
| manzana | varchar(5) as (lpad(mnz_cnp, 5, '0')) |  |
| prd_cnp | varchar(5) |  |
| predio | varchar(5) as (lpad(prd_cnp, 5, '0')) |  |
| rol | varchar(15) as (concat(comuna, manzana, predio)) |  |
| cmn_bc_cnp | varchar(5) |  |
| comuna_bc | varchar(5) as (lpad(cmn_bc_cnp, 5, '0')) |  |
| mnz_bc_cnp | varchar(5) |  |
| manzana_bc | varchar(5) as (lpad(mnz_bc_cnp, 5, '0')) |  |
| prd_bc_cnp | varchar(5) |  |
| predio_bc | varchar(5) as (lpad(prd_bc_cnp, 5, '0')) |  |
| rol_bc | varchar(15) as (concat(comuna_bc, manzana_bc, predio_bc)) |  |
| factor_prorrateo | decimal(8,6) |  |
| pos | varchar(1) |  |
| fecha_carga_dw | datetime |  |
| periodo | mediumint |  |

## av30_stage.brmaecontot

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_comuna_actual | varchar(5) |  |
| manzana_actual | varchar(5) |  |
| num_predio_actual | varchar(5) |  |
| pre_avl_total | decimal(20,0) |  |
| pre_avl_exento | decimal(20,0) |  |
| pre_avl_afecto | decimal(20,0) |  |
| pre_avl_exento_ajustado | decimal(20,0) |  |
| reav_avl_exento | decimal(20,0) |  |
| reav_avl_afecto | decimal(20,0) |  |
| pre_neta | decimal(20,0) |  |
| pre_adicional | decimal(20,0) |  |
| pre_sobretasa | decimal(20,0) |  |
| pre_st_0275 | decimal(20,0) |  |
| cuota_comparacion | decimal(20,0) |  |
| cuota_base | decimal(20,0) |  |
| ind_cuota_base | varchar(1) |  |
| pre_total_pago | decimal(20,0) |  |
| ajustada | pre_concepto varchar(1) |  |
| reav1_neta | decimal(20,0) |  |
| reav1_adicional | decimal(20,0) |  |
| reav1_sobretasa | decimal(20,0) |  |
| reav1_sin_alza_gradual | decimal(20,0) |  |
| reav1_total | decimal(20,0) |  |
| reav1_concepto | varchar(1) |  |
| reav2_neta | decimal(20,0) |  |
| reav2_adicional | decimal(20,0) |  |
| reav2_sobretasa | decimal(20,0) |  |
| reav2_sin_alza_gradual | decimal(20,0) |  |
| reav2_total | decimal(20,0) |  |
| reav2_concepto | varchar(1) |  |
| destino | varchar(1) |  |
| ubicacion | varchar(1) |  |
| ano_termino_exencion | decimal(4,0) |  |
| simulacion | decimal(4,0) |  |
| es_sne | varchar(1) |  |
| afecto_coef_comercial | varchar(1) |  |
| es_dfl2 | varchar(1) |  |
| vigencia_futura | varchar(1) |  |
| area_homogenea | varchar(6) |  |
| tiene_bien_comun | varchar(1) |  |
| es_padre | varchar(1) |  |
| tipo_carta | varchar(2) |  |
| eac_origen | varchar(2) |  |
| area_homogenea_origen | varchar(6) |  |
| contribucion_con_bam | decimal(20,0) |  |
| cod_exencion1 | varchar(5) |  |
| fin_exencion1 | decimal(4,0) |  |
| cod_exencion2 | varchar(5) |  |
| fin_exencion2 | decimal(4,0) |  |
| rut_propietario | varchar(10) |  |
| rut_propietario_dv | varchar(1) |  |
| comuna_cnp | varchar(5) |  |
| manzana_cnp | varchar(5) |  |
| predio_cnp | varchar(5) |  |
| rol | varchar(15) as (concat(comuna_cnp, manzana_cnp, predio_cnp)) |  |

Constraints de tabla:

- `-- igual a pre_avl_exento`
- `a menos que la exencion venza el anho de la simulacion
    reav_avl_total decimal(20,0)`
- `-- cuota anterior`

## av30_stage.coef_clasificacion_construccion_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| variable | varchar(100) | not null |
| valor_modelo1 | decimal(20,15) | not null |
| valor_modelo2 | decimal(20,15) | not null |

Constraints de tabla:

- `primary key (variable)`

## av30_stage.coef_valorizacion_construccion_ml

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| variable | varchar(100) | not null |
| valor_modelo1 | decimal(20,15) | not null |
| valor_modelo2 | decimal(20,15) | not null |

Constraints de tabla:

- `primary key (variable)`

## av30_stage.datos_terreno_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| cod_ah | varchar(6) |  |
| cod_excepcion | varchar(5) |  |
| factor_excepcion | decimal(4,2) |  |
| factor_guia_terreno | decimal(4,2) |  |

Constraints de tabla:

- `primary key (rol)`

## av30_stage.giro

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| comuna_actual | varchar(5) |  |
| manzana_actual | varchar(5) |  |
| predio_actual | varchar(5) |  |
| neta_sem | decimal(20,0) |  |
| adicional_sem | decimal(20,0) |  |
| sobretasa_sem | decimal(20,0) |  |
| sobret_0275_sem | decimal(20,0) |  |
| aseo_sem | decimal(20,0) |  |
| comuna | varchar(5) as (lpad(comuna_actual, 5, '0')) |  |
| manzana | varchar(5) as (lpad(manzana_actual, 5, '0')) |  |
| predio | varchar(5) as (lpad(predio_actual, 5, '0')) |  |
| rol | varchar(15) as (concat(comuna, manzana, predio)) |  |

## av30_stage.linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| peac_eacs_codigo | varchar(5) |  |
| pnb_manzana_cnp | varchar(5) |  |
| pnb_predio_cnp | varchar(5) |  |
| lp_tipo_linea | varchar(1) |  |
| lp_numero | decimal(4,0) |  |
| lp_avaluo_total | decimal(20,0) |  |
| lp_agno_construccion | decimal(4,0) |  |
| lp_superficie_volumen | decimal(10,2) |  |
| lp_coef_corrector_com | decimal(6,2) |  |
| lp_otro_coef | decimal(6,2) |  |
| lp_fondo | decimal(9,0) |  |
| lp_coef_uso_exclusivo | decimal(5,2) |  |
| lp_coef_corrector_terr | decimal(5,2) |  |
| lp_coes_codigo | varchar(5) |  |
| lp_aj_superf | decimal(5,2) |  |
| lp_aj_cexcep_fac | decimal(5,2) |  |
| peri_agno_mes | decimal(6,0) |  |
| fecha_registro | datetime |  |
| comuna | varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')) |  |
| manzana | varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')) |  |
| predio | varchar(5) as (lpad(pnb_predio_cnp, 5, '0')) |  |
| rol | varchar(15) as (concat(comuna, manzana, predio)) |  |

Constraints de tabla:

- `-- EAC
    pnb_comuna_cnp varchar(5)`
- `-- superficie o volumen de la linea
    lp_numero_pisos decimal(4,0)`
- `-- numero de pisos de linea de construccion
    lp_coef_guia_com decimal(6,2)`
- `-- otro coeficiente
    lp_superficie decimal(15,2)`
- `-- superficie de linea de tierra segun tipo (Ha o m2)
    lp_coef_guia decimal(6,2)`
- `-- coeficiente guia terreno no agricola
    lp_frente decimal(8,2)`
- `-- codigo condicion especial
    lp_tiex_codigo varchar(5)`
- `-- identificador exencion
    lp_zdcs_codigo varchar(6)`
- `-- area homogenea para EAC 7`
- `zona caracteristicas similares para EAC 04
    lp_dest_codigo varchar(5)`
- `-- destino
    lp_caco decimal(3,0)`
- `-- calidad de construccion
    lp_clco_codigo varchar(5)`
- `-- clase de construccion
    lp_esco_codigo varchar(5)`
- `-- estado conservacion
    lp_seco_codigo varchar(3)`
- `-- sector comuna
    lp_clss_codigo varchar(5)`
- `-- subclase de suelo
    lp_coef_edad_construccion decimal(6,3)`
- `-- ajuste superficie (terreno)
    lp_aj_frefondo decimal(5,2)`
- `-- ajuste frente fondo (terreno)
    lp_aj_altura decimal(5,2)`
- `-- ajuste caso excepcional (terreno)
    lp_aj_cexcep_cod varchar(5)`
- `-- codigo ajuste caso excepcional (terreno)
    lp_fecha_carga_dw varchar(30)`
- `primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp, lp_tipo_linea, lp_numero)`

## av30_stage.linea_sim

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) |  |
| tipo | varchar(5) | not null |
| num_linea | decimal(4,0) | not null |
| superficie | decimal(11,2) |  |
| cod_exencion | varchar(5) |  |
| ano_construccion | decimal(4,0) |  |
| cod_clase | varchar(5) |  |
| calidad | decimal(2,0) |  |
| numero_piso | decimal(3,0) |  |
| cod_condicion | varchar(5) |  |
| sector | varchar(3) |  |
| cod_suelo | varchar(5) |  |
| frente | decimal(8,2) |  |
| fondo | decimal(9,0) |  |
| cod_excepcion | varchar(5) |  |
| factor_corrector_terreno | decimal(5,2) |  |
| factor_excepcion | decimal(5,2) |  |
| factor_frente_fondo | decimal(5,2) |  |
| factor_guia_terreno | decimal(5,2) |  |
| factor_superficie | decimal(5,2) |  |
| factor_condicion | decimal(5,2) |  |
| factor_corrector_comercial | decimal(6,2) |  |
| factor_depreciacion | decimal(6,3) |  |
| factor_guia_comercial | decimal(6,2) |  |
| factor_otros | decimal(6,2) |  |
| avaluo | decimal(20,0) |  |

Constraints de tabla:

- `-- factores terreno
    factor_altura decimal(5,2)`
- `-- factores suelo
    factor_rebaja_camino decimal(5,2)`
- `-- factores construccion
    factor_comuna decimal(5,2)`
- `primary key (rol, tipo, num_linea)`

## av30_stage.nomina

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| comuna | varchar(5) |  |
| nombre_comuna | varchar(100) |  |
| conara | varchar(5) |  |
| manzana | varchar(5) |  |
| predio | varchar(5) |  |
| ubicacion | varchar(5) |  |
| cambio_ubicacion | varchar(100) |  |
| aplica_reavaluo | varchar(5) |  |
| aplica_sobretasa | varchar(5) |  |
| aplica_reavaluo_final | varchar(5) |  |
| aplica_sobretasa_final | varchar(5) |  |
| avaluo | decimal(20,0) |  |
| sobretasa | decimal(20,0) |  |
| rol | varchar(15) as (concat(lpad(comuna, 5, '0'), lpad(manzana, 5, '0'), lpad(predio, 5, '0'))) |  |

## av30_stage.predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| peac_eacs_codigo | varchar(5) |  |
| pnb_comuna_cnp | varchar(5) |  |
| pnb_manzana_cnp | varchar(5) |  |
| pnb_predio_cnp | varchar(5) |  |
| peac_grco_codigo | varchar(5) |  |
| peac_ubicacion | varchar(5) |  |
| peac_dest_codigo | varchar(5) |  |
| peac_ind_exencion_total | varchar(1) |  |
| peac_ind_fallo | varchar(1) |  |
| peac_ind_siniestro | varchar(1) |  |
| peac_ind_otro_1 | varchar(5) |  |
| peac_ind_otro_2 | varchar(5) |  |
| peac_ind_otro_3 | varchar(5) |  |
| peac_avaluo_lin_constr | decimal(20,0) |  |
| peac_avaluo_lin_tierra | decimal(20,0) |  |
| peac_avaluo_total | decimal(20,0) |  |
| peac_avaluo_agroindustrial | decimal(20,0) |  |
| peac_avaluo_casa_patronal | decimal(20,0) |  |
| peac_avaluo_exento | decimal(20,0) |  |
| peac_avaluo_oocc | decimal(20,0) |  |
| peac_avaluo_global | decimal(20,0) |  |
| peac_avaluo_redondeo | decimal(20,0) |  |
| peac_tiex_codigo1 | varchar(5) |  |
| peac_agno_term_exencion1 | decimal(4,0) |  |
| peac_tiex_codigo2 | varchar(5) |  |
| peac_agno_term_exencion2 | decimal(4,0) |  |
| peac_peri_agno_vig_desde | decimal(4,0) |  |
| peac_peri_semestre_vig_desde | decimal(1,0) |  |
| peac_peri_agno_vig_hasta | decimal(4,0) |  |
| peac_peri_semestre_vig_hasta | decimal(1,0) |  |
| peac_dile_codigo_dispo1 | varchar(5) |  |
| peac_dile_codigo_dispo2 | varchar(5) |  |
| peac_dile_codigo_dispo3 | varchar(5) |  |
| peac_dile_codigo_dispo4 | varchar(5) |  |
| peac_dile_codigo_dispo5 | varchar(5) |  |
| peac_dile_codigo_dispo6 | varchar(5) |  |
| peac_superficie_lin_tierra | decimal(15,2) |  |
| peac_dole_regional | varchar(5) |  |
| peac_dole_numero | varchar(10) |  |
| peac_dole_agno | decimal(4,0) |  |
| peac_dole_fecha_emision | varchar(10) |  |
| peac_contr_ultima_resol | varchar(20) |  |
| peac_mov_tipo_movimiento | varchar(10) |  |
| peac_mov_unidad | varchar(10) |  |
| peac_mov_agno | decimal(4,0) |  |
| peac_mov_folio | varchar(10) |  |
| peac_mov_fecha_fiscalizacion | varchar(10) |  |
| peac_mov_fecha_formulario | varchar(10) |  |
| cont_rut_fiscalizador | varchar(10) |  |
| cont_dv_fiscalizador | varchar(1) |  |
| peac_mov_rut_fiscalizador | varchar(10) |  |
| peac_mov_dv_fiscalizador | varchar(1) |  |
| peac_mov_clave_peticion | varchar(10) |  |
| peac_mov_folio_peticion | varchar(10) |  |
| peac_mov_fecha_peticion | varchar(10) |  |
| peac_mov_codigo_peticion | varchar(10) |  |
| peac_mto_exencion_casa_patronal | varchar(10) |  |
| peac_agno_termino_oomm | decimal(4,0) |  |
| peac_distancia_a_camino | decimal(10,0) |  |
| peac_porc_ajuste | decimal(5,2) |  |
| peac_mosaico | varchar(10) |  |
| peac_tica_codigo | varchar(5) |  |
| peac_ind_otro_4 | varchar(5) |  |
| peac_tian_codigo | varchar(5) |  |
| pren_comuna_cnp_padre | varchar(5) |  |
| pren_manzana_cnp_padre | varchar(5) |  |
| pren_predio_cnp_padre | varchar(5) |  |
| peac_ind_renovacion_urbana | varchar(5) |  |
| peac_ind_padre_hijo | varchar(5) |  |
| peac_ind_copropiedad | varchar(5) |  |
| peac_rnur_numero | decimal(10,0) |  |
| peac_ultima_linea_tierra | decimal(4,0) |  |
| peac_ultima_linea_cons | varchar(10) |  |
| peac_tipo_exencion | varchar(5) |  |
| peac_agno_calculo_exencion | decimal(4,0) |  |
| peac_sem_calculo_exencion | varchar(1) |  |
| peac_tiop_codigo | varchar(5) |  |
| peac_tiex_porc_exen1 | decimal(5,2) |  |
| peac_tiex_porc_exen2 | decimal(5,2) |  |
| peac_ortofoto | varchar(10) |  |
| peac_huso | varchar(10) |  |
| peac_utm_este | decimal(10,0) |  |
| peac_utm_norte | decimal(10,0) |  |
| peac_bc_tipo_coprop | varchar(5) |  |
| peac_causal_anu_stasa | varchar(5) |  |
| peac_cas_anu_ano | decimal(4,0) |  |
| peac_cas_anu_sem | decimal(1,0) |  |
| peac_causal_apli_stasa | varchar(5) |  |
| peac_cas_ini_ano | decimal(4,0) |  |
| peac_cas_ini_sem | decimal(1,0) |  |
| peac_cas_ter_ano | decimal(4,0) |  |
| peac_cas_ter_sem | decimal(1,0) |  |
| peac_cas_decrmu_num | varchar(10) |  |
| peac_cas_decrmu_ano | decimal(4,0) |  |
| peac_piso_maximo | decimal(4,0) |  |
| peac_marca_munic_1 | varchar(10) |  |
| peac_marca_munic_2 | varchar(10) |  |
| peac_marca_munic_3 | varchar(10) |  |
| peac_marca_munic_4 | varchar(10) |  |
| peac_subdestino | varchar(10) |  |
| peri_agno_mes | decimal(6,0) |  |
| peac_fecha_carga_dw | varchar(30) |  |
| fecha_registro | datetime |  |
| comuna | varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')) |  |
| manzana | varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')) |  |
| predio | varchar(5) as (lpad(pnb_predio_cnp, 5, '0')) |  |
| rol | varchar(15) as (concat(comuna, manzana, predio)) |  |
| rol_padre | varchar(15) as (concat(comuna_padre, manzana_padre, predio_padre)) |  |

Constraints de tabla:

- `comuna_padre varchar(5) as (
        case when trim(pren_comuna_cnp_padre) = '' then null else lpad(pren_comuna_cnp_padre, 5, '0') end)`
- `manzana_padre varchar(5) as (
        case when trim(pren_manzana_cnp_padre) = '' then null else lpad(pren_manzana_cnp_padre, 5, '0') end)`
- `predio_padre varchar(5) as (
        case when trim(pren_predio_cnp_padre) = '' then null else lpad(pren_predio_cnp_padre, 5, '0') end)`
- `primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)`

## av30_stage.predio_descartado

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |

## av30_stage.predio_ext

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| pnb_comuna_cnp | varchar(5) |  |
| pnb_manzana_cnp | varchar(5) |  |
| pnb_predio_cnp | varchar(5) |  |
| pnb_ind_existencia | varchar(1) |  |
| pnb_agno_vigencia | decimal(4,0) |  |
| pnb_sem_vigencia | decimal(1,0) |  |
| pnb_fojas_cbr | varchar(10) |  |
| pnb_numero_cbr | decimal(10,0) |  |
| pnb_agno_cbr | decimal(4,0) |  |
| pnb_fecha_cbr | varchar(10) |  |
| pnb_comu_codigo_postal | varchar(10) |  |
| pnb_cod_postal_postal | varchar(10) |  |
| pnb_cod_postal_predial | varchar(10) |  |
| pnb_direccion_postal | varchar(100) |  |
| pnb_direccion_predial | varchar(100) |  |
| pnb_pob_villa_predial | varchar(100) |  |
| pnb_cont_rut | varchar(10) |  |
| pnb_cont_dv | varchar(1) |  |
| pnb_prop_rut | varchar(10) |  |
| pnb_prop_dv_rut | varchar(1) |  |
| pnb_prop_nombre | varchar(100) |  |
| pnb_comuna_cnp_matriz | varchar(5) |  |
| pnb_manzana_cnp_matriz | varchar(5) |  |
| pnb_predio_cnp_matriz | varchar(5) |  |
| pnb_comuna_actual | varchar(5) |  |
| pnb_manzana_actual | varchar(5) |  |
| pnb_predio_actual | varchar(5) |  |
| pnb_ultimo_eac_aplicado | varchar(5) |  |
| pnb_pago_contribucion | varchar(5) |  |
| pnb_perm_edif_num | varchar(10) |  |
| pnb_perm_edif_fecha | varchar(10) |  |
| pnb_recep_num | varchar(10) |  |
| pnb_recep_fecha | varchar(10) |  |
| pnb_decre_term_num | varchar(10) |  |
| pnb_decre_term_fecha | varchar(10) |  |
| peri_agno_mes | decimal(6,0) |  |
| pnb_fecha_carga_dw | varchar(30) |  |
| comuna | varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')) |  |
| manzana | varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')) |  |
| predio | varchar(5) as (lpad(pnb_predio_cnp, 5, '0')) |  |
| rol | varchar(15) as (concat(comuna, manzana, predio)) |  |

Constraints de tabla:

- `primary key(pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)`

## av30_stage.predio_sim

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) |  |
| avaluo_terreno | decimal(20,0) |  |
| avaluo_construccion | decimal(20,0) |  |
| avaluo | decimal(20,0) |  |
| avaluo_exento | decimal(20,0) |  |

Constraints de tabla:

- `primary key(rol)`

## av30_stage.predios_a_eliminar

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |

Constraints de tabla:

- `primary key (rol)`

## av30_stage.predios_alges

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| num_pisos | int |  |
| unidades_en_bc | int |  |
| vuc_alges | decimal(20, 12) |  |
| zona_norte | int |  |
| zona_centro | int |  |
| zona_sur | int |  |
| zona_austral | int |  |
| altura | int |  |
| calidad_dummy | int |  |
| calidad | int |  |
| mtrl_acero | int |  |
| mtrl_adobe | int |  |
| mtrl_albanileria | int |  |
| mtrl_hormigon | int |  |
| mtrl_madera | int |  |
| mtrl_prefabricado | int |  |
| cons_0_1979 | int |  |
| cons_1980_1999 | int |  |
| cons_2000_2009 | int |  |
| cons_2010_ | int |  |
| dest_bodega_hab | int |  |
| dest_comercio | int |  |
| dest_equipamiento | int |  |
| dest_estacionamiento | int |  |
| dest_habitacional | int |  |
| dest_oficina | int |  |
| dest_otros | int |  |
| dest_productivo | int |  |
| vc_alges | decimal(20, 12) |  |
| vc_simple | decimal(20, 12) |  |
| p1 | decimal(20, 15) |  |
| p2 | decimal(20, 15) |  |

Constraints de tabla:

- `primary key (rol)`

## av30_stage.simlinpre

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| dec_cmn_cnp | varchar(5) |  |
| dec_mnz_cnp | varchar(5) |  |
| dec_prd_cnp | varchar(5) |  |
| rol | varchar(15) as (concat(dec_cmn_cnp, dec_mnz_cnp, dec_prd_cnp)) |  |
| dec_cod_eac | varchar(2) |  |
| dec_tipo_lin | varchar(1) |  |
| dec_nro | decimal(4,0) |  |
| dec_avaluo | decimal(20,0) |  |
| dec_cod_cls_cons | varchar(2) |  |
| dec_cod_cld_cons | varchar(1) |  |
| dec_ano_cons | decimal(4) |  |
| dec_sup_vol | varchar(7) |  |
| dec_nro_piso | varchar(3) |  |
| dec_cfc_gui_cmr | decimal(6,2) |  |
| dec_cfc_crr_cmr | decimal(6,2) |  |
| dec_cfc_otro | decimal(6,2) |  |
| dec_cfc_dep | decimal(6,3) |  |
| dec_cod_dst | varchar(1) |  |
| dec_cod_cnd_esp | varchar(2) |  |
| dec_cod_est_cons_agr | varchar(1) |  |
| des_sup | decimal(11,2) |  |
| des_tipo_lna_trr | varchar(1) |  |
| des_cod_sec_cmn_agr | varchar(2) |  |
| des_cod_tip_exn | varchar(3) |  |
| des_cod_suelo | varchar(3) |  |
| det_cfc_gui | decimal(5,2) |  |
| det_cfc_crr | decimal(5,2) |  |
| det_frn | decimal(6,2) |  |
| det_fondo | varchar(9) |  |
| det_ind_geo | varchar(1) |  |
| det_cfc_uso_exclu | decimal(5,2) |  |
| det_cod_ah | varchar(6) |  |
| det_aj_sup | decimal(4,2) |  |
| det_aj_ff | decimal(4,2) |  |
| det_aj_alt | decimal(4,2) |  |
| det_aj_fac_excep | decimal(4,2) |  |
| det_aj_cod_excep | varchar(2) |  |

## av30_stage.simparbcm

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(10) |  |
| comuna | varchar(5) |  |
| manzana | varchar(5) |  |
| predio | varchar(5) |  |
| eac_bc | varchar(10) |  |
| comuna_bc | varchar(5) |  |
| manzana_bc | varchar(5) |  |
| predio_bc | varchar(5) |  |
| cnp | varchar(15) |  |
| pos | varchar(1) |  |
| factor_prorrateo | decimal(8,6) |  |

## av30_stage.simpreeac

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| de_cmn_cnp | varchar(5) |  |
| de_mnz_cnp | varchar(5) |  |
| de_prd_cnp | varchar(5) |  |
| rol | varchar(15) as (concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp)) |  |
| de_cod_eac | varchar(2) |  |
| de_cod_dst | varchar(1) |  |
| de_cod_per_vgn_ini | varchar(5) |  |
| ano_vigencia_desde | decimal(4) as (convert(substring(de_cod_per_vgn_ini, 1, 4), unsigned integer)) |  |
| de_cod_per_vgn_fin | varchar(5) |  |
| ano_vigencia_hasta | decimal(4) as (convert(substring(de_cod_per_vgn_fin, 1, 4), unsigned integer)) |  |
| de_ubc | varchar(1) |  |
| de_mon_avl_tot | decimal(20,0) |  |
| de_mon_avl_exe | decimal(20,0) |  |
| de_tip_avl_exe | varchar(1) |  |
| de_mon_avl_ter | decimal(20,0) |  |
| de_mon_avl_con | decimal(20,0) |  |
| de_cod_exen_1 | varchar(3) |  |
| de_cod_exen_2 | varchar(3) |  |
| de_ano_ter_exen_1 | decimal(4,0) |  |
| de_ano_ter_exen_2 | decimal(4,0) |  |
| de_cod_grp_cmn_excep | varchar(1) |  |
| de_otro | varchar(4) |  |
| de_ind_es_bcm | varchar(1) |  |
| de_ind_tiene_bcm | varchar(1) |  |
| de_ind_prd_padre | varchar(1) |  |
| de_eac_padre | varchar(2) |  |
| de_rol_cnp_padre | varchar(15) |  |
| de_tot_unid_padre | decimal(4,0) |  |
| de_tot_unid_bc1 | decimal(4,0) |  |
| de_tot_unid_bc2 | decimal(4,0) |  |
| de_tip_anul_sobret | varchar(1) |  |
| de_mon_avl_glo | decimal(20,0) |  |
| de_mon_avl_glo_ant | decimal(20,0) |  |
| de_area_homogenea | varchar(6) |  |
| de_ind_abandono | varchar(1) |  |
| de_per_ini_stasa | varchar(5) |  |
| de_ia_per_term | varchar(5) |  |
| porc_exe_1 | decimal(9,3) |  |
| porc_exe_2 | decimal(9,3) |  |
| de_piso_max | decimal(3,0) |  |
| de_marca_mun | varchar(3) |  |
| de_sup_terreno | decimal(12,2) |  |

## av30_stage.valor_suelo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_stage.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| vers | varchar(2) | not null |
| cod_comuna | varchar(5) | not null |
| sector | varchar(3) | not null |
| clase | varchar(5) | not null |
| valor1 | decimal(15,4) | not null |
| valor2 | decimal(15,4) |  |
| valor3 | decimal(15,4) |  |

Constraints de tabla:

- `primary key (vers, cod_comuna, sector, clase)`

## av30_verificacion.sim0_dif_avaluo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_verificacion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| rol_padre | varchar(15) |  |
| tiene_bien_comun | decimal(1) |  |
| avaluo_vigente | decimal(20) |  |
| avaluo_simulacion | decimal(20) |  |
| analisis | varchar(500) |  |

Constraints de tabla:

- `primary key (id_proceso, rol)`

## av30_verificacion.sim0_dif_avaluo_construccion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_verificacion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| rol | varchar(15) | not null |
| linea | int | not null |
| avaluo_vigente | decimal(20) |  |
| avaluo_simulacion | decimal(20) |  |
| analisis | varchar(500) |  |

Constraints de tabla:

- `primary key (id_proceso, rol, linea)`

## av30_verificacion.sim0_dif_avaluo_exento

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_verificacion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| rol | varchar(15) | not null |
| tipo | varchar(5) | not null |
| rol_padre | varchar(15) |  |
| avaluo_vigente | decimal(20) |  |
| avaluo_exento_vigente | decimal(20) |  |
| avaluo_simulacion | decimal(20) |  |
| avaluo_exento_simulacion | decimal(20) |  |
| analisis | varchar(500) |  |

Constraints de tabla:

- `primary key (id_proceso, rol)`

## av30_verificacion.sim0_dif_avaluo_terreno

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_verificacion.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | int | not null |
| rol | varchar(15) | not null |
| linea | int | not null |
| avaluo_vigente | decimal(20) |  |
| avaluo_simulacion | decimal(20) |  |
| analisis | varchar(500) |  |

Constraints de tabla:

- `primary key (id_proceso, rol, linea)`

## avaluo30.ah_valor_altura

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| descripcion | varchar(100) |  |
| piso_desde | int |  |
| piso_hasta | int |  |
| factor | decimal(10,3) |  |
| num_predios_bc | int |  |
| num_predios_otros | int |  |

Constraints de tabla:

- `primary key (cod_comuna, cod_ah)`

## avaluo30.avaluo_alges

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| avaluo_simple | decimal(25,10) |  |
| avaluo_pp | decimal(25,10) |  |
| avaluo_sii | decimal(25) |  |
| valor_muestra_uf | decimal(25,10) |  |
| valor_peso | decimal(25,10) |  |

Constraints de tabla:

- `primary key (rol)`

## avaluo30.comuna_proceso

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| cod_comuna | varchar(5) | not null |
| procesar | int |  |

Constraints de tabla:

- `primary key (cod_comuna)`

## avaluo30.conjunto_predios

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_qa.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_conjunto | mediumint | not null default 1 |
| comuna_cnp | varchar(5) |  |
| manzana_cnp | varchar(5) |  |
| predio_cnp | varchar(5) |  |
| comuna | varchar(5) as (lpad(comuna_cnp, 5, '0')) |  |
| manzana | varchar(5) as (lpad(manzana_cnp, 5, '0')) |  |
| predio | varchar(5) as (lpad(predio_cnp, 5, '0')) |  |
| rol | varchar(15) as (concat(comuna, manzana, predio)) |  |

## avaluo30.dif_sim0_avaluo_linea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_qa.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| tipo_linea | varchar(5) |  |
| num_linea | decimal(4,0) |  |
| diferencia | varchar(100) |  |

Constraints de tabla:

- `unique (id_proceso, rol, tipo_linea, num_linea, diferencia)`

## avaluo30.dif_sim0_avaluo_predio

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_qa.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| diferencia | varchar(100) | not null |

Constraints de tabla:

- `primary key (id_proceso, rol, diferencia)`

## avaluo30.diferencia

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_qa.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| tipo | varchar(30) |  |
| cod_comuna | varchar(5) |  |
| tipo_linea | varchar(5) |  |
| num_linea | decimal(4,0) |  |
| sector | varchar(5) |  |
| cod_clase | varchar(5) |  |
| monto_diferencia | decimal(20) |  |
| situacion | varchar(100) |  |

Constraints de tabla:

- `index idx_dif(rol)`

## avaluo30.eac_operacion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| eac | varchar(5) | not null |

Constraints de tabla:

- `primary key (eac)`

## avaluo30.error_log

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | auto_increment primary key |
| err_time | timestamp | default current_timestamp |
| err_code | int |  |
| err_msg | text |  |

## avaluo30.historia

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| fecha | datetime | default current_timestamp |
| texto | varchar(100) |  |

Constraints de tabla:

- `primary key (id)`

## avaluo30.linea_construccion_avaluo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_linea | decimal(4,0) | not null |
| avaluo_sii | decimal(20,0) |  |
| tipo | varchar(1) as (case when avaluo_alges is | not null then 'A' else 'S' end) |
| avaluo_sii_usado | decimal(20,0) as (case when avaluo_alges is | null then avaluo_sii else 0 end) |
| avaluo | decimal(20,0) as (coalesce(avaluo_alges, avaluo_sii)) |  |

Constraints de tabla:

- `-- avaluo
    avaluo_alges decimal(20,0)`
- `primary key (id_proceso, rol, num_linea)`

## avaluo30.predio_construccion_avaluo

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| num_lineas_sii | int |  |
| avaluo_alges | decimal(20,0) | not null |
| avaluo_sii | decimal(20,0) | not null |
| avaluo_alges_bc | decimal(20,0) | not null |
| avaluo_sii_bc | decimal(20,0) | not null |
| avaluo | decimal(20,0) as (avaluo_alges + avaluo_sii) |  |
| avaluo_bc | decimal(20,0) as (avaluo_alges_bc + avaluo_sii_bc) |  |

Constraints de tabla:

- `-- avaluo
    num_lineas_alges int`
- `primary key (id_proceso, rol)`

## avaluo30.revision

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_qa.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| comuna | varchar(5) |  |
| manzana | varchar(5) |  |
| predio | varchar(5) |  |
| rol | varchar(15) as (concat(lpad(comuna, 5, '0'), lpad(manzana, 5, '0'), lpad(predio, 5, '0'))) |  |
| rol_bc | varchar(15) |  |
| descripcion | varchar(100) |  |
| situacion | varchar(100) |  |

## avaluo30.rol_proceso

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| rol | varchar(15) | not null |
| procesar | int |  |

Constraints de tabla:

- `primary key (rol)`

## avaluo30.tarea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| id_proceso | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| tarea | varchar(500) | not null |
| inicio | datetime(3) | not null |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |

Constraints de tabla:

- `primary key (id)`
- `unique (id_proceso, cod_comuna, tarea)`

## avaluo30.variacion_comuna

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_avaluo30.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| simulacion | int |  |
| cod_comuna | varchar(5) | not null |
| avaluo_vigente | decimal(20) | not null |
| avaluo_simulacion | decimal(20) | not null |
| cuota1_vigente | decimal(20) | not null |
| cuota1_simulacion | decimal(20) | not null |

Constraints de tabla:

- `primary key (simulacion, cod_comuna)`

## proceso_export

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint |  |

## prueba

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_sim_predio.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null |
| rol | varchar(15) | not null |
| descripcion | varchar(100) |  |

Constraints de tabla:

- `-- rol cnp
    nombre varchar(50) not null`
- `primary key (id_proceso, rol, nombre)`

## tarea

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id | int | not null auto_increment |
| id_proceso | mediumint | not null |
| cod_comuna | varchar(5) | not null |
| tarea | varchar(500) | not null |
| inicio | datetime(3) | not null |
| fin | datetime(3) |  |
| duracion | int as (round(timestampdiff(microsecond, inicio, fin) / 1000)) |  |

Constraints de tabla:

- `primary key (id)`
- `unique (id_proceso, cod_comuna, tarea)`

## ubicacion_ah

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_param_terreno.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint | not null default -1 |
| cod_comuna | varchar(5) | not null |
| cod_ah | varchar(6) | not null |
| cod_ubicacion | varchar(5) |  |

Constraints de tabla:

- `primary key (id_proceso, cod_comuna, cod_ah)`

## ultima_simulacion

Fuente: `/Users/juancla/proyectos/sii/reavaluo/git/simulaciones/30/ddl/create_tables_proceso.sql`

| Columna | Tipo | Constraints |
| --- | --- | --- |
| id_proceso | mediumint |  |

