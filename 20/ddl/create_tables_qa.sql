use qa;

-- drop tables

drop table if exists simulaciones_comparacion cascade;

-- create tables

create table simulaciones_comparacion
(
    id_simulacion_10 mediumint not null,
    id_simulacion_20 mediumint not null
);