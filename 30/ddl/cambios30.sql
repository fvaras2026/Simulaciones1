-- 21/jun/2025

-- procesamiento simulacion comuna 01101
call avaluo30.sim_main(
    'NAG 2026, sim 0',
    1.23, -- ojo, no se si esta tomando este valor...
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
    activo,
    descripcion
) values (
    'comuna_exenta',
    now(),
    '19',
    391,
    1,
    'comuna exenta EAC 14, para sim 0'
);

insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '05101');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12301');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12302');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12304');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12401');

alter table av30_proceso.proceso add id_param_comuna_exenta mediumint;

load data infile '/Users/Shared/factor_depreciacion_eac14.csv'
into table av30_param_construccion.factor_depreciacion
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(
    cod_clase,
    depreciacion,
    max_depreciacion
)
set id_param = 393;

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    tipo_moneda_montos,
    moneda_montos,
    activo
) values (
    'valor_construccion',
    now(),
    '14',
    '$',
    20221,
    1
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    id_ref,
    activo,
    descripcion
) values (
    'valor_construccion',
    now(),
    '19',
    395,
    1,
    'valores construccion EAC 14, para sim 0'
);

update av30_proceso.param_compuesto
   set activo = 0
 where eac = '19'
   and nombre = 'valor_construccion'
   and id < 395;

load data infile '/Users/Shared/valor_construccion_eac14.csv'
into table av30_param_construccion.valor_construccion
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(
    cod_clase,
    calidad,
    valor
)
set id_param = 395;

-- TODO: corregir carga de catastro! fondo 0 => null!
update av30_catastro.linea
   set fondo_ext = null
 where tipo_terreno = 1
   and fondo_ext = 0;
