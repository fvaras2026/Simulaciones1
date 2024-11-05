-- drop tables
/*
drop table if exists avl_proceso.factor_avaluo_global cascade;
drop table if exists avl_proceso.param_compuesto cascade;
drop table if exists avl_proceso.param_proceso cascade;
drop table if exists avl_proceso.proceso cascade;
drop table if exists avl_proceso.tasas cascade;
drop table if exists avl_proceso.tasa cascade;
drop table if exists avl_proceso.eac cascade;
drop table if exists avl_proceso.tipo_serie cascade;
*/

-- create tables

create sequence avl_proceso.seq_proceso;

create table avl_proceso.proceso (
    id integer default avl_proceso.seq_proceso.nextval not null,
    tipo varchar2(20) not null, -- simulacion, test, resultado_esperado, ...
    id_reavaluo integer not null,
    rol_cnp varchar2(15), -- rol al que corresponde el proceso si es individual
    fecha_proceso date default trunc(sysdate) not null,
    id_param_predio_proceso integer,
    id_resultado_esperado integer,
    tasador varchar2(20),
    estado varchar2(20) default 'creado' not null,
    es_final number(1) default 0 not null,
    descripcion varchar2(100),
    eliminado number(1,0),
    fecha_insercion date default sysdate not null,
    constraint proc_pk primary key (id),
    constraint proc_reav_fk foreign key (id_reavaluo) references avl_eac.reavaluo(id),
    constraint proc_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp),
    constraint proc_pppr_fk foreign key (id_param_predio_proceso) references avl_param.param_compuesto(id),
    constraint proc_proc_rslt_fk foreign key (id_resultado_esperado) references avl_proceso.proceso(id)
);

create index avl_proceso.idx_proc_ravl on avl_proceso.proceso(id_reavaluo);

grant references, select on avl_proceso.proceso to avl_calculo;

create table avl_proceso.historia_proceso (
    id_proceso integer not null,
    fecha date default sysdate not null,
    usuario varchar2(20) not null,
    estado_anterior varchar2(20) not null,
    estado_nuevo varchar2(20) not null,
    descripcion varchar2(100),
    constraint prhi_pk primary key (id_proceso, fecha),
    constraint prhi_proc_fk foreign key (id_proceso) references avl_proceso.proceso(id)
);

create table avl_proceso.predio (
    id_proceso integer not null,
    rol_cnp varchar2(15) not null,
    fecha_insercion date default sysdate not null,
    eac number(4) not null,
    eac_base number(4),
    cod_comuna_actual varchar2(5) not null,
    manzana_actual varchar2(5) not null,
    predio_actual varchar2(5) not null,
    rol_cnp_padre varchar2(15),
    tipo varchar2(5) not null,
    tipo_sne varchar2(5),
    es_sne number(1),
    tipo_camino varchar2(5),
    distancia_a_camino number(10,2),
    tiene_bien_comun number(1) check(tiene_bien_comun in (0,1)),
    cod_destino varchar2(5) not null,
    cod_ubicacion varchar2(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')),
    id_calculo integer,
    -- TODO: considerar agregar vigencia, como referencia
    superficie number(12,2) not null,
    superficie_terreno number(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion number(12,2), -- suma de superficie de lineas de construccion
    superficie_hijos number(12,2), -- suma de superficie de partes (en predios compuestos)
    superficie_agregada number(12,2),
    volumen_construccion number(12,2), -- suma de volumen de lineas de construccion
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    piso_maximo number(3),
    otro varchar2(4),
    -- datos de avaluo para catastro
    avaluo_terreno number(20),
    avaluo_construccion number(20),
    avaluo_global number(20),
    avaluo_agroindustrial number(20),
    avaluo_casa_patronal number(20),
    avaluo_obras_complementarias number(20),
    avaluo_total number(20),
    avaluo_exento number(20),
    moneda_avaluo_exento number(5),
    tipo_abandono varchar2(5),
    anulacion_sobretasa varchar2(5),
    inicio_periodo_sobretasa number(5),
    fin_periodo_sobretasa number(5),
    eliminado number(1) check(eliminado in (0,1)),
    fecha_eliminacion date,
    constraint pprd_pk primary key (id_proceso, rol_cnp),
    constraint pprd_proc_fk foreign key (id_proceso) 
        references avl_proceso.proceso(id) on delete cascade,
    constraint pprd_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp),
    constraint pprd_pprd_fk foreign key (id_proceso, rol_cnp_padre) references avl_proceso.predio(id_proceso, rol_cnp)
);

alter table avl_proceso.predio add cod_comuna_cnp as (substr(rol_cnp, 1, 5));
alter table avl_proceso.predio add manzana_cnp as (substr(rol_cnp, 6, 5));
alter table avl_proceso.predio add predio_cnp as (substr(rol_cnp, 11, 5));
alter table avl_proceso.predio add rol_actual as (cod_comuna_actual || manzana_actual || predio_actual);
alter table avl_proceso.predio add es_predio_individual as (case when tipo = 'IN' then 1 else 0 end);
alter table avl_proceso.predio add es_predio_padre as (case when tipo = 'PA' then 1 else 0 end);
alter table avl_proceso.predio add es_predio_hijo as (case when tipo = 'HI' then 1 else 0 end);
alter table avl_proceso.predio add es_bien_comun as (case when tipo = 'BC' then 1 else 0 end);
alter table avl_proceso.predio add tipo_sne_carta as (
        case coalesce(tipo_sne, '_')
             when 'SNE' then 1
             when 'PA'  then 2
             when 'PL'  then 3
             else            0
        end);
alter table avl_proceso.predio add ano_inicio_vigencia as (extract(year from fecha_inicio_vigencia));
alter table avl_proceso.predio add ano_fin_vigencia as (extract(year from fecha_fin_vigencia));

create index avl_proceso.idx_pprd_cmna on avl_proceso.predio(cod_comuna_actual);
create index avl_proceso.idx_pprd_mnza on avl_proceso.predio(cod_comuna_actual, manzana_actual);
create index avl_proceso.idx_pprd_pred on avl_proceso.predio(rol_cnp_padre);
create index avl_proceso.idx_pprd_ract on avl_proceso.predio(rol_actual);
create index avl_proceso.idx_pprd_cmnc on avl_proceso.predio(cod_comuna_cnp);
create index avl_proceso.idx_pprd_tipc on avl_proceso.predio(tipo, cod_comuna_cnp);
-- tal vez se pueda eliminar idx_prd_cmncnp, no me queda claro que se este usando

-- necesario para queries que van a eac_base, para obtener el IPC (por ej, calcula_cuota_base)
create index avl_proceso.idx_pprd_eacb on avl_proceso.predio(eac_base);

grant select on avl_proceso.predio to avl_calculo;

create table avl_proceso.exencion_predio (
    id_proceso integer not null,
    rol_cnp varchar2(15) not null, 
    cod_exencion varchar2(5) not null,
    ano_exencion number(4) not null,
    factor_exencion decimal(10,6) not null,
    fecha_insercion date default sysdate not null,
    fecha_creacion date default sysdate not null,
    fecha_modificacion date,
    constraint pprx_pk primary key (id_proceso, rol_cnp, cod_exencion, ano_exencion),
    constraint pprx_pprd_fk foreign key (id_proceso, rol_cnp) 
        references avl_proceso.predio(id_proceso, rol_cnp) on delete cascade
);

create index avl_proceso.idx_pprx_pprd on avl_proceso.exencion_predio(id_proceso, rol_cnp);

grant select on avl_proceso.exencion_predio to avl_calculo;

create table avl_proceso.linea (
    id_proceso integer not null,
    rol_cnp varchar2(15) not null,
    tipo_linea varchar2(1) not null,
    linea number(4) not null,
    fecha_insercion date default sysdate not null,
    superficie number(11,2),
    cantidad_pisos number(3),
    cod_destino varchar2(2),
    -- datos linea construccion    
    ano_construccion number(4),
    clase_construccion varchar2(2),
    calidad_construccion number(2),
    cod_condicion_especial varchar2(5),
    -- datos linea suelo
    sector varchar2(3),
    clase_suelo varchar2(2),
    -- datos linea terreno
    area_homogenea varchar2(6),
    frente number(8,2),
    fondo_ext number(9),
    cod_coef_caso_excepcional varchar2(5),
    -- otros
    cod_exencion varchar2(5),
    -- coeficientes construccion
    coef_comuna number(5,2),
    coef_condicion number(5,2),
    coef_corrector_comercial number(6,2),
    coef_depreciacion number(6,3),
    coef_guia_comercial number(6,2),
    coef_otros number(6,2),
    -- coeficientes suelo
    coef_rebaja_camino number(5,2),
    -- coeficientes terreno
    coef_altura number(5,2),
    coef_area_homogenea number(5,2),
    coef_corrector_terreno number(5,2),
    coef_caso_excepcional number(5,2),
    coef_frente_fondo number(5,2),
    coef_guia_terreno number(5,2),
    coef_superficie number(5,2),
    -- calculo
    avaluo number(20),
    constraint plin_pk primary key (id_proceso, rol_cnp, tipo_linea, linea),
    constraint plin_pprd_fk foreign key (id_proceso, rol_cnp) 
        references avl_proceso.predio(id_proceso, rol_cnp) on delete cascade,
    constraint plin_line_fk foreign key (rol_cnp, tipo_linea, linea) 
        references avl_catastro.linea(rol_cnp, tipo_linea, linea)
);

alter table avl_proceso.linea add cod_comuna_cnp as (substr(rol_cnp, 1, 5));
alter table avl_proceso.linea add manzana_cnp as (substr(rol_cnp, 6, 5));
alter table avl_proceso.linea add predio_cnp as (substr(rol_cnp, 11, 5));
alter table avl_proceso.linea add tipo_construccion as (case when tipo_linea = 'C' then 1 else 0 end);
alter table avl_proceso.linea add tipo_terreno as (case when tipo_linea = 'T' then 1 else 0 end);
alter table avl_proceso.linea add fondo_calc as 
                (case when frente is null then null
                      when tipo_linea = 'T' and frente > 0 then greatest(superficie / frente, 1) 
                      else 0 
                 end);
alter table avl_proceso.linea add fondo as 
                (coalesce(fondo_ext, 
                          case when frente is null then null
                               when tipo_linea = 'T' and frente > 0 then greatest(superficie / frente, 1) 
                               else 0 
                          end));
alter table avl_proceso.linea add cuoc_frente_fondo as 
                (case when tipo_linea = 'T' and coalesce(fondo_ext, frente) > 0 
                           then frente / coalesce(fondo_ext, greatest(superficie / frente, 1))
                      else 0 
                 end);

create index avl_proceso.idx_plin_cmna on avl_proceso.linea(id_proceso, substr(rol_cnp, 1, 5));

grant select on avl_proceso.linea to avl_calculo;

create table avl_proceso.bien_comun (
    id_proceso integer not null,
    rol_cnp_predio varchar2(15) not null,
    rol_cnp_bien_comun varchar2(15) not null,
    fecha_insercion date default sysdate not null,
    coef_prorrateo number(8,6) not null,
    constraint pbcm_pk primary key (id_proceso, rol_cnp_predio, rol_cnp_bien_comun),
    constraint pbcm_pred_pr_fk foreign key (id_proceso, rol_cnp_predio) 
        references avl_proceso.predio(id_proceso, rol_cnp) on delete cascade,
    constraint pbcm_pred_bc_fk foreign key (id_proceso, rol_cnp_bien_comun) 
        references avl_proceso.predio(id_proceso, rol_cnp),
    constraint pbcm_bcmn_fk foreign key (rol_cnp_predio, rol_cnp_bien_comun) 
        references avl_catastro.bien_comun(rol_cnp_predio, rol_cnp_bien_comun)
);

create index avl_proceso.idx_pbcm_pred on avl_proceso.bien_comun(id_proceso, rol_cnp_predio);

grant select on avl_proceso.bien_comun to avl_calculo;

create table avl_proceso.giro (
    id_proceso integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_total number(20) not null,
    exencion_comuna number(20),
    exencion_destino number(20),
    exencion_hijos number(20),
    exencion_plenos_derechos number(20),
    cod_exencion varchar2(5),
    ano_exencion number(4),
    coef_exencion number(10,6),
    exencion_coeficiente number(20),
    tipo_exencion varchar2(5),
    avaluo_exento number(20) not null,
    cuota_sin_alza_gradual number(20) not null, -- cuota semestral
    constraint giro_pk primary key (id_proceso, rol_cnp),
    constraint giro_proc_pk foreign key (id_proceso)
        references avl_proceso.proceso(id) on delete cascade
);

grant select on avl_proceso.giro to avl_calculo;

create table avl_proceso.giro_actualizado (
    id_proceso integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_total number(20) not null,
    exencion_comuna number(20),
    exencion_destino number(20),
    exencion_hijos number(20),
    exencion_plenos_derechos number(20),
    cod_exencion varchar2(5),
    ano_exencion number(4),
    coef_exencion number(10,6),
    exencion_coeficiente number(20),
    avaluo_exento number(20) not null,
    tipo_exencion as (
        case avaluo_exento
             when exencion_comuna          then 'COMNA'
             when exencion_destino         then 'DESTN'
             when exencion_coeficiente     then 'COEFE'
             when exencion_hijos           then 'HIJOS'
             when exencion_plenos_derechos then 'PLEDE'
             else '_'
        end),
    cuota_sin_alza_gradual number(20) not null, -- cuota semestral
    constraint giac_pk primary key (id_proceso, rol_cnp),
    constraint giac_proc_pk foreign key (id_proceso)
        references avl_proceso.proceso(id) on delete cascade
);

grant select on avl_proceso.giro_actualizado to avl_calculo;

-- AQUI VOY ...

create table avl_proceso.tasa (
    eac varchar2(10) not null,
    cod_comuna varchar2(5),
    cod_destino varchar2(5),
    avaluo_desde number(20,0) not null,
    avaluo_hasta number(20,0),
    tasa number(5,3) not null,
    unique (eac, cod_comuna, cod_destino, avaluo_desde)
);

-- tabla desnormalizada, asume 3 rangos (y 2 tasas, min y max):
--   0       <= avaluo < avaluo1: tasa = 0
--   avaluo1 <= avaluo < avaluo2: tasa = tasa1 (min)
--   avaluo2 <= avaluo:           tasa = tasa2 (max)
create table avl_proceso.tasas (
    eac varchar2(10) not null,
    cod_comuna varchar2(5),
    cod_destino varchar2(5),
    avaluo1 number(20,0) not null,
    tasa1 number(5,3) not null,
    avaluo2 number(20,0),
    tasa2 number(5,3),
    unique (eac, cod_comuna, cod_destino)
);

create table avl_proceso.param_proceso (
    id mediumint not null auto_increment,

    nombre varchar2(100),

    eac varchar2(10) not null,
  
    es_simulacion0 number(1,0) not null default 0,

    factor_terreno number(5,2) not null default 1,
    factor_construccion number(5,2) not null default 1,

    ano_proceso number(4,0),

    moneda_simulacion number(5,0) not null,      -- semestre de la moneda a utilizar: 20231, ...
    
    beneficio_casa_patronal number(20,0),
    moneda_beneficio_casa_patronal number(5,0),  -- si null, -> moneda EAC

    monto_exencion number(20,0),                 -- si null, se calcula monto de exencion con regla de crecimiento proporcional con avaluo
    moneda_monto_exencion number(5,0),           -- si null, -> moneda EAC

    monto_tasa_baja number(20,0),                -- si null, se calcula monto de tasa baja con regla de crecimiento proporcional con avaluo (TODO: revisar!)
    moneda_monto_tasa_baja number(5,0),          -- si null, -> moneda EAC

    exencion_plenos_derechos number(20,0),
    moneda_exencion_plenos_derechos number(5,0), -- si null, -> moneda EAC

    cuota_vigente_minima number(8,0),
    moneda_cuota_vigente_minima number(5,0),     -- si null, -> moneda simulacion

    cuota_base_minima number(8,0) not null,
    moneda_cuota_base_minima number(5,0),        -- si null, -> moneda simulacion

    usa_datos_catastro number(1,0) not null default 0,
    calcula_factor_frente_fondo number(1,0) not null default 0,

    primary key (id)
);

create table avl_proceso.param_compuesto (
    id mediumint not null auto_increment,
    nombre varchar2(50) not null,
    fecha_creacion datetime not null,
    eac varchar2(10) not null,
    id_ref mediumint,
    activo number(1,0) not null default 1,
    descripcion varchar2(100),
    -- informacion particular para ciertos parametros
    tipo_moneda_montos varchar2(5), -- '$', 'UF', o algun otro, por el momento solo soportamos '$'
    moneda_montos number(5,0),    -- semestre moneda, si tipo_moneda_montos = '$'
    foreign key fk_pcmp_pcmp(id_ref) references avl_proceso.param_compuesto(id),
    primary key (id)
);

/*
create table avl_proceso.eac_base (
    id_proceso mediumint not null default -1,
    eac_base varchar2(10) not null,
    factor_avaluo_global number(9,6) not null,
    procesar int not null default 1,
    primary key (id_proceso, eac_base)
);
*/

create table avl_proceso.simulacion_sas (
    eac varchar2(10) not null,
    simulacion mediumint not null,
    primary key (eac, simulacion)
);

create table avl_proceso.factor_avaluo_global (
    id_param mediumint not null,
    eac_base varchar2(10) not null,
    factor_avaluo_global number(9,6) not null,
    foreign key fk_favg_prmc(id_param) references avl_proceso.param_compuesto(id),
    primary key (id_param, eac_base)
);

/*
create table proceso_tasa (
    id_proceso mediumint not null default -1,
    cod_comuna varchar2(5),
    cod_destino varchar2(5),
    desde_avaluo number(20,0) not null,
    hasta_avaluo number(20,0),
    tasa number(5,3) not null,
    descripcion varchar2(100),
    unique (id_proceso, cod_comuna, cod_destino, desde_avaluo)
);

-- tabla desnormalizada, asume 3 rangos (y 2 tasas, min y max):
--   0       <= avaluo < avaluo1: tasa = 0
--   avaluo1 <= avaluo < avaluo2: tasa = tasa1 (min)
--   avaluo2 <= avaluo:           tasa = tasa2 (max)
create table proceso_tasa_2 (
    id_proceso mediumint not null default -1,
    cod_comuna varchar2(5),
    cod_destino varchar2(5),
    avaluo1 number(20,0) not null,
    tasa1 number(5,3) not null,
    avaluo2 number(20,0),
    tasa2 number(5,3),
    descripcion varchar2(100),
    unique (id_proceso, cod_comuna, cod_destino)
);

create table proceso_export (
    id_proceso mediumint
);

create table tarea (
    id int not null auto_increment,
    id_proceso mediumint not null,
    cod_comuna varchar2(5) not null,
    tarea varchar2(500) not null,
    inicio datetime(3) not null,
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id),
    unique (id_proceso, cod_comuna, tarea)
);

create table ultima_simulacion(
    id_proceso mediumint
);


alter table eac_base 
 add constraint fk_ebaeac_prc
    foreign key (id_proceso) 
    references proceso (id) 
    on delete no action on update no action;

alter table eac_base 
 add constraint fk_ebaeac_eac
    foreign key (eac) 
    references eac (eac) 
    on delete no action on update no action;

alter table eac_base 
 add constraint fk_ebaeac_eacbase
    foreign key (eac_base) 
    references eac (eac) 
    on delete no action on update no action;

alter table eac_tasa
 add constraint fk_etaeac
    foreign key (eac) 
    references eac (eac) 
    on delete no action on update no action;

alter table proceso 
 add constraint fk_simeac
    foreign key (eac)
    references eac (eac) 
    on delete cascade on update no action;

alter table proceso_tasa
 add constraint fk_ptapro
    foreign key (id_proceso) 
    references proceso (id) 
    on delete no action on update no action;


insert into avaluo30.proceso(
    id,
    simulacion,
    eac,
    tipo,
    tipo_simulacion,
    es_final,
    descripcion,
    fecha_creacion,
    fecha_proceso,
    cuota_base_minima,
    factor_terreno,
    factor_construccion,
    piso_ref,
    tipo_moneda_terreno,
    tipo_moneda_construccion,
    moneda_terreno,
    moneda_construccion,
    monto_uf,
    moneda_simulacion,
    procesa_solo_sne,
    calcula_avaluo_exento_habitacional,
    calcula_factor_frente_fondo
)
values(
    -1,        -- id
    -1,        -- simulacion
    '15',      -- eac
    'default', -- tipo
    'P',       -- tipo simulacion: poblamiento
    0,         -- es final
    'default', -- descripcion
    now(),     -- fecha creacion
    sysdate(), -- fecha proceso
    15064,     -- cuota base minima
    1,         -- factor terreno
    1,         -- factor construccion
    5,         -- piso ref
    '$',       -- tipo moneda terreno
    '$',       -- tipo moneda construccion
    20212,     -- moneda terreno
    20212,     -- moneda construccion
    29766.28,  -- monto UF
    20231,     -- moneda giro
    1,         -- procesa solo SNE
    0,         -- calcula avaluo exento habitacional
    0          -- calcula coef frente fondo
    );
*/