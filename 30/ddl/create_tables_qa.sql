use avaluo30;

/* drop tables */
drop table if exists avaluo30.diferencia cascade;

create table avaluo30.diferencia(
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(30),
    cod_comuna varchar(5),
    tipo_linea varchar(5),
    num_linea decimal(4,0),
    sector varchar(5),
    cod_clase varchar(5),
    monto_diferencia decimal(20),
    situacion varchar(100),
    index idx_dif(rol)
);
