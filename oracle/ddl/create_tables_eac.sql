create table avl_eac.serie (
    codigo varchar2(5) not null,
    nombre varchar2(100) not null,
    agricola number(1) not null check (agricola in (0,1)),
    sne number(1) not null check (sne in (0,1)),
    cod_serie_base varchar2(5),
    numero_cuotas number(2) not null, -- # cuotas semestrales
    procesa_construccion number(1) not null check (procesa_construccion in (0,1)),
    procesa_suelo number(1) not null check (procesa_suelo in (0,1)),
    procesa_terreno number(1) not null check (procesa_terreno in (0,1)),
    contempla_monto_exencion number(1) not null check (contempla_monto_exencion in (0,1)),
    incluye_sobretasa_100 number(1) not null check (incluye_sobretasa_100 in (0,1)),
    incluye_sobretasa_025 number(1) not null check (incluye_sobretasa_025 in (0,1)),
    constraint srie_pk primary key (codigo),
    constraint srie_srie_fk foreign key (cod_serie_base) references avl_eac.serie(codigo)
);

grant select on avl_eac.serie to avl_calculo;
grant select on avl_eac.serie to avl_proceso;

create table avl_eac.eac (
    eac number(4) not null,
    cod_serie varchar2(5) not null,
    ano number(4) not null,
    moneda number(5) not null,
    max_incremento_cuota_1 number(3,2) not null,
    max_incremento_cuota_n number(3,2) not null,
    constraint eac_pk primary key (eac),
    constraint eac_srie_fk foreign key (cod_serie) references avl_eac.serie(codigo)
);

grant select on avl_eac.eac to avl_calculo;

create table avl_eac.coeficiente (
    tipo varchar2(1) not null check (tipo in ('C', 'S', 'T')),
    coeficiente varchar2(20) not null,
    descripcion varchar2(100),
    ano_inicio number(4) not null,
    ano_fin number(4),
    constraint coef_pk primary key (tipo, coeficiente)
);

grant select on avl_eac.coeficiente to avl_calculo;
 
create table avl_eac.uso_coeficiente (
    cod_serie varchar2(5) not null,
    tipo varchar2(1) not null check (tipo in ('C', 'S', 'T')),
    coeficiente varchar2(20) not null,
    constraint ucoe_pk primary key (cod_serie, tipo, coeficiente),
    constraint ucoe_srie_fk foreign key (cod_serie) references avl_eac.serie(codigo),
    constraint ucoe_coef_fk foreign key (tipo, coeficiente) references avl_eac.coeficiente(tipo, coeficiente)
);

grant select on avl_eac.uso_coeficiente to avl_calculo;

create sequence avl_eac.seq_reavaluo;

create table avl_eac.reavaluo (
    id integer default avl_eac.seq_reavaluo.nextval not null,
    eac number(4) not null,
    cod_serie varchar2(5) not null,
    descripcion varchar2(100),
    ano number(4) not null,
    moneda number(5) not null,
    constraint ravl_pk primary key (id),
    constraint ravl_eac_fk foreign key (eac) references avl_eac.eac(eac),
    constraint ravl_srie_fk foreign key (cod_serie) references avl_eac.serie(codigo),
    constraint ravl_unique unique(eac, cod_serie, ano)
);

grant select on avl_eac.reavaluo to avl_calculo;
grant select on avl_eac.reavaluo to avl_proceso;
grant references on avl_eac.reavaluo to avl_calculo;
grant references on avl_eac.reavaluo to avl_param;
grant references on avl_eac.reavaluo to avl_proceso;

create table avl_eac.tasa (
    id_reavaluo integer not null,
    cod_destino varchar2(5) not null,
    avaluo_desde number(20) not null,
    avaluo_hasta number(20),
    tasa number(5,3) not null,
    constraint tasa_pk primary key (id_reavaluo, cod_destino, avaluo_desde),
    constraint tasa_reav_fk foreign key (id_reavaluo) 
        references avl_eac.reavaluo(id) on delete cascade
);

grant select on avl_eac.tasa to avl_calculo;
grant select on avl_eac.tasa to avl_proceso;