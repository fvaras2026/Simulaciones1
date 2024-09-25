create sequence avl_calculo.seq_calculo;

create table avl_calculo.calculo (
    id integer default avl_calculo.seq_calculo.nextval not null,
    id_proceso integer not null,
    simulacion number(5) not null,
    fecha_creacion date default sysdate not null,
    id_parametros integer not null,
    es_final number(1) not null,
    descripcion varchar2(100) not null,
    -- resultados proceso
    avaluo_vigente number(20),
    avaluo_simulado number(20),
    monto_exencion_base number(20),
    monto_exencion_ext number(20),
    monto_tasa_baja_base number(20),
    monto_tasa_baja_ext number(20),
    -- columnas calculadas
    constraint calc_pk primary key (id),
    constraint calc_proc_pk foreign key (id_proceso) references avl_proceso.proceso(id),
    constraint calc_parm_pk foreign key (id_parametros) references avl_param_general.parametros(id)
);
