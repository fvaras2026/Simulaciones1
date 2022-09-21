use qa;

/* drop tables */
drop table if exists diferencia cascade;

create table diferencia(
    id_proceso_1 mediumint not null,
    id_proceso_2 mediumint not null,
    rol varchar(15) not null,
    rol_actual varchar(15),
    tipo varchar(30),
    cod_comuna varchar(5),
    cod_comuna_actual varchar(5),
    tipo_linea varchar(5),
    num_linea decimal(4,0),
    tipo_construccion decimal(1,0) as (case when tipo_linea = 'CO' then 1 else 0 end), 
    tipo_terreno decimal(1,0) as (case when tipo_linea in ('TA','TN') then 1 else 0 end),
    monto_diferencia decimal(20),
    situacion varchar(100),
    dif_factores_terreno decimal(1,0) not null default 0,
    dif_factores_construccion decimal(1,0) not null default 0,
    dif_terreno decimal(1,0) not null default 0,
    dif_construccion decimal(1,0) not null default 0,
    dif_predio decimal(1,0) not null default 0,
    dif_exencion decimal(1,0) not null default 0,
    index idx_dif(rol)
);


create table qa.dif_contrib(
    rol varchar(15) not null,
    primary key (rol)
);

create table qa.predio_informe(
    situacion varchar(100),
    rol varchar(15) not null,
    primary key (situacion, rol)
);

/*
create table ultima_simulacion(
    id_proceso mediumint
);
*/

insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo,
       cod_comuna,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_terreno)
select s.id_catastro, 
       s.id, 
       v.rol, 
       v.tipo, 
       substr(rol, 1, 5) cod_comuna, 
       'TA' tipo_linea, 
       v.num_linea, 
       'dif coef altura', 
       1 dif_factores_terreno 
  from qa.v_ultima_simulacion s,
       qa.v_dif_coef_altura v;

insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo,
       cod_comuna,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_terreno)
select s.id_catastro, 
       s.id, 
       v.rol, 
       v.tipo, 
       substr(rol, 1, 5) cod_comuna, 
       'TA' tipo_linea, 
       v.num_linea, 
       'dif coef corrector terreno', 
       1 dif_factores_terreno 
  from qa.v_ultima_simulacion s,
       qa.v_dif_coef_corrector_terreno v;

insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo,
       cod_comuna,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_terreno)
select s.id_catastro, 
       s.id, 
       v.rol, 
       v.tipo, 
       substr(rol, 1, 5) cod_comuna, 
       'TA' tipo_linea, 
       v.num_linea, 
       'dif coef caso excepcional', 
       1 dif_factores_terreno 
  from qa.v_ultima_simulacion s,
       qa.v_dif_coef_excepcion v;

insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo,
       cod_comuna,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_terreno)
select s.id_catastro, 
       s.id, 
       v.rol, 
       v.tipo, 
       substr(rol, 1, 5) cod_comuna, 
       'TA' tipo_linea, 
       v.num_linea, 
       'dif coef frente fondo', 
       1 dif_factores_terreno 
  from qa.v_ultima_simulacion s,
       qa.v_dif_coef_frente_fondo v;

insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo,
       cod_comuna,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_terreno)
select s.id_catastro, 
       s.id, 
       v.rol, 
       v.tipo, 
       substr(rol, 1, 5) cod_comuna, 
       'TA' tipo_linea, 
       v.num_linea, 
       'dif coef guia terreno', 
       1 dif_factores_terreno 
  from qa.v_ultima_simulacion s,
       qa.v_dif_coef_guia_terreno v;

insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo,
       cod_comuna,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_terreno)
select s.id_catastro, 
       s.id, 
       v.rol, 
       v.tipo, 
       substr(rol, 1, 5) cod_comuna, 
       'TA' tipo_linea, 
       v.num_linea, 
       'dif coef superficie', 
       1 dif_factores_terreno 
  from qa.v_ultima_simulacion s,
       qa.v_dif_coef_superficie v;

insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo,
       situacion
       )
select distinct
       d.id_proceso_1,
       d.id_proceso_2,
       p.rol_padre,
       'padre',
       'diferencia en hijos'
  from qa.v_ultima_simulacion s
  join qa.diferencia d
        on d.tipo = 'hijo'
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.rol = d.rol; 

commit;
