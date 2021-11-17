/* drop tables */
drop table if exists sim_linea_comp cascade;
drop table if exists sim_predio_comp cascade;

create table sim_linea_comp(
    id_simulacion_1 mediumint not null,
    id_simulacion_2 mediumint not null,
    rol varchar(15) not null,
    rol_actual varchar(15) not null,
    tipo varchar(5) not null,
    tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    num_linea decimal(4,0) not null,
    cod_comuna varchar(5),
    cod_ah varchar(6),
    factores_iguales decimal(1,0) not null,
    avaluo_1 decimal(20,0),
    avaluo_2 decimal(20,0),
    
    primary key (id_simulacion_1, id_simulacion_2, rol, tipo, num_linea),
    index idx_lincmp_linea(rol, tipo, num_linea)
);

create table sim_predio_comp(
    id_simulacion_1 mediumint not null,
    id_simulacion_2 mediumint not null,
    rol varchar(15) not null,
    rol_actual varchar(15) not null,
    tipo varchar(5),
    cod_comuna varchar(5) not null,
    cod_comuna_actual varchar(5) not null,
    factores_iguales decimal(1,0) not null,
    avaluo decimal(20,0),
    avaluo_exento decimal(20,0),
    
    primary key (id_simulacion_1, id_simulacion_2, rol),
    index idx_precmp_rol(rol)
);
