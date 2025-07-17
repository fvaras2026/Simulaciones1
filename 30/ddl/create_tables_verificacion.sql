create table av30_verificacion.sim0_dif_avaluo_terreno(
    id_proceso int not null,
    rol varchar(15) not null,
    linea int not null,
    avaluo_vigente decimal(20),
    avaluo_simulacion decimal(20),
    analisis varchar(500),
    primary key (id_proceso, rol, linea)
);

create table av30_verificacion.sim0_dif_avaluo_construccion(
    id_proceso int not null,
    rol varchar(15) not null,
    linea int not null,
    avaluo_vigente decimal(20),
    avaluo_simulacion decimal(20),
    analisis varchar(500),
    primary key (id_proceso, rol, linea)
);

create table av30_verificacion.sim0_dif_avaluo(
    id_proceso int not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    rol_padre varchar(15),
    tiene_bien_comun decimal(1),
    avaluo_vigente decimal(20),
    avaluo_simulacion decimal(20),
    analisis varchar(500),
    primary key (id_proceso, rol)
);

create table av30_verificacion.sim0_dif_avaluo_exento(
    id_proceso int not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    rol_padre varchar(15),
    avaluo_vigente decimal(20),
    avaluo_exento_vigente decimal(20),
    avaluo_simulacion decimal(20),
    avaluo_exento_simulacion decimal(20),
    analisis varchar(500),
    primary key (id_proceso, rol)
);
