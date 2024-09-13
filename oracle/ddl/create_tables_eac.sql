alter user avl_eac quota 100M on data;

create table avl_eac.serie (
    codigo varchar2(5) not null,
    nombre varchar2(100) not null,
    agricola number(1) not null check (agricola in (0, 1)),
    sne number(1) not null check (sne in (0, 1)),
    cod_serie_base varchar2(5),
    numero_cuotas number(2) not null, -- # cuotas semestrales
    procesa_construccion number(1) not null check (procesa_construccion in (0, 1)),
    procesa_suelo number(1) not null check (procesa_suelo in (0, 1)),
    procesa_terreno number(1) not null check (procesa_terreno in (0, 1)),
    incluye_sobretasa number(1) not null check (incluye_sobretasa in (0, 1)),
    incluye_adicional_025 number(1) not null check (incluye_adicional_025 in (0, 1)),
    primary key (codigo),
    foreign key (cod_serie_base) references avl_eac.serie(codigo)
);

create table avl_eac.eac (
    eac number(4) not null,
    cod_serie varchar2(5) not null,
    ano number(4) not null,
    moneda number(5) not null,
    max_incremento_cuota_1 number(3,2) not null,
    max_incremento_cuota_n number(3,2) not null,
    primary key (eac),
    foreign key (cod_serie) references avl_eac.serie(codigo)
);

create table avl_eac.coeficiente (
    tipo varchar2(1) not null check (tipo in ('C', 'S', 'T')),
    coeficiente varchar2(20) not null,
    descripcion varchar2(100),
    ano_inicio number(4) not null,
    ano_fin number(4),
    primary key (tipo, coeficiente)
);

create table avl_eac.uso_coeficiente (
    cod_serie varchar2(5) not null,
    tipo varchar2(1) not null check (tipo in ('C', 'S', 'T')),
    coeficiente varchar2(20) not null,
    primary key (cod_serie, tipo, coeficiente),
    foreign key (cod_serie) references avl_eac.serie(codigo),
    foreign key (tipo, coeficiente) references avl_eac.coeficiente(tipo, coeficiente)
);

create sequence avl_eac.seq_reavaluo;

create table avl_eac.reavaluo (
    id number default avl_eac.seq_reavaluo.nextval not null,
    eac number(4) not null,
    cod_serie varchar2(5) not null,
    descripcion varchar2(100),
    ano number(4) not null,
    moneda number(5) not null,
    primary key (id),
    foreign key (eac) references avl_eac.eac(eac),
    foreign key (cod_serie) references avl_eac.serie(codigo)
);
