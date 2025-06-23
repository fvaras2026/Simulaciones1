-- 21/jun/2025

-- procesamiento simulacion comuna 01101
call avaluo30.sim_main(
    'NAG 2026, sim 0',
    1.23,
    'catastro',
    'simulacion',
    null, -- p_cod_direccion_regional
    '01101',
    '2026, sim 0',
    @p_id_proceso);

create table av30_param_giro.comuna_exenta (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    foreign key fk_coex_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna)
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo
) values (
    'comuna_exenta',
    now(),
    '14',
    1
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    id_ref,
    activo
) values (
    'comuna_exenta',
    now(),
    '19',
    391,
    1
);

insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '05101');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12301');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12302');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12304');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12401');

alter table av30_proceso.proceso add id_param_comuna_exenta mediumint;
