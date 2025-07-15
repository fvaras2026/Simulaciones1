create table dif_avaluo_terreno(
    rol varchar(15) not null,
    linea int not null,
    avaluo_vigente decimal(20),
    avaluo_simulacion decimal(20),
    analisis varchar(500),
    primary key (rol, linea)
);

create table dif_avaluo_construccion(
    rol varchar(15) not null,
    linea int not null,
    avaluo_vigente decimal(20),
    avaluo_simulacion decimal(20),
    analisis varchar(500),
    primary key (rol, linea)
);

create table dif_avaluo_predio(
    rol varchar(15) not null,
    avaluo_vigente decimal(20),
    avaluo_simulacion decimal(20),
    analisis varchar(500),
    primary key (rol)
);
