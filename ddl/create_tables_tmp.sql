/* drop tables */

drop table if exists tmp_predio_ah cascade;

create /* temporary */ table tmp_predio_ah
(
    rol varchar(15) not null,
    cod_ah varchar(6),
    primary key (rol)
);
