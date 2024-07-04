create table av30_proceso.test (
    id mediumint not null auto_increment,
    nombre varchar(100) not null,
    eac varchar(5) not null,
    id_padre mediumint,
    primary key (id)
);

create table av30_proceso.test_predio (
    id_test mediumint not null,
    prueba varchar(20) not null,
    rol varchar(15) not null,
    descripcion varchar(100) not null,
    primary key (id_test, prueba, rol)
);

alter table av30_proceso.test 
 add constraint fk_test_padre
    foreign key (id_padre)
    references av30_proceso.test (id) 
    on delete cascade on update no action;

alter table av30_proceso.test add unique index idx_test_nombre(nombre);
 