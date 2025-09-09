create table av30_simulacion.proceso_opt_factor_pisos (
    id int not null auto_increment,
    descripcion varchar(100),
    id_conjunto_predios mediumint not null,
    inicio datetime(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    foreign key fk_pofp_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade,
    primary key (id)
);

create table av30_simulacion.iter_tune (
    id int not null auto_increment,
    num_pisos int not null,
    id_proceso_opt_factor_pisos int not null,
    id_conjunto_predios mediumint not null,
    num_iteraciones int not null,
    inicio datetime(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    foreign key fk_ittu_pofp(id_proceso_opt_factor_pisos) 
    foreign key fk_ittu_pofp(id_proceso_opt_factor_pisos) 
        references av30_simulacion.proceso_opt_factor_pisos(id)
        on delete cascade,
    foreign key fk_ittu_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade,
    primary key (id)
);

create table av30_simulacion.iter_tune_param (
    id_proceso int not null,
    id_iter_tune int not null,
    iteracion int not null,
    factor1 decimal(5,2) not null,
    factor2 decimal(5,2) not null,
    factor3 decimal(5,2) not null,
    factor4 decimal(5,2) not null,
    factor5 decimal(5,2) not null,
    diferencia_valor_esperado decimal(20,4),
    num_predios_avaluo_cercano int,
    inicio datetime(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    es_optimo decimal(1),
    foreign key fk_itpa_ittu(id_iter_tune) 
        references av30_simulacion.iter_tune(id)
        on delete cascade,
    primary key (id_proceso)
);

create table av30_simulacion.iter_tune_param_predio (
    id_proceso int not null,
    rol varchar(15) not null,
    avaluo_muestra decimal(20,4),
    avaluo_simulacion decimal(20,4),
    diferencia_avaluo decimal(20,4) as (avaluo_simulacion - 0.6 * avaluo_muestra),
    foreign key fk_itpp_itpa(id_proceso) 
        references av30_simulacion.iter_tune_param(id_proceso)
        on delete cascade,
    primary key (id_proceso, rol)
);
