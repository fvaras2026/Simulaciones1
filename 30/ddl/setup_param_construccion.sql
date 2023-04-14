create table av30_param_construccion.factor_construccion (
    id_proceso mediumint not null default -1,
    codigo varchar(5),
    nombre varchar(100),
    factor decimal(5,2),
    primary key (id_proceso, codigo)
);

insert into av30_param_construccion.factor_construccion (codigo, nombre, factor) values('AL', 'altillo',               0.6);
insert into av30_param_construccion.factor_construccion (codigo, nombre, factor) values('CA', 'construcción abierta',  1.0);
insert into av30_param_construccion.factor_construccion (codigo, nombre, factor) values('CI', 'construcción interior', 0.8);
insert into av30_param_construccion.factor_construccion (codigo, nombre, factor) values('MS', 'mansarda',              0.8);
insert into av30_param_construccion.factor_construccion (codigo, nombre, factor) values('PZ', 'piso zócalo',           0.8);
insert into av30_param_construccion.factor_construccion (codigo, nombre, factor) values('SB', 'subterráneo',           0.7);
