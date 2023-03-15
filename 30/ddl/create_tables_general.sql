use av30_general;

/* drop tables */

drop table if exists av30_general.cambio_moneda cascade;
drop table if exists av30_general.caso_excepcional cascade;
drop table if exists av30_general.clase_definicion cascade;
drop table if exists av30_general.rol_proceso cascade;
drop table if exists av30_general.comuna_proceso cascade;
drop table if exists av30_general.comuna cascade;
drop table if exists av30_general.condicion_construccion cascade;
drop table if exists av30_general.destino cascade;
drop table if exists av30_general.direccion_regional cascade;
drop table if exists av30_general.exencion cascade;
drop table if exists av30_general.log cascade;
drop table if exists av30_general.rol_cambio_comuna cascade;

-- create functions
drop function if exists avaluo30.nombre_moneda;

delimiter //

create 
-- definer = jnavarro 
function avaluo30.nombre_moneda(
    moneda int
) returns varchar(6) deterministic
begin
    return concat(cast((moneda div 10) as char(4)), '/', cast((moneda mod 10) as char(1)));
end;
//

delimiter ;

/* create tables */

create table cambio_moneda (
    moneda1 decimal(5,0) not null,
    moneda1_nombre varchar(6) as (concat(cast((moneda1 div 10) as char(4)), '/', cast((moneda1 mod 10) as char(1)))),
    moneda2 decimal(5,0) not null,
    moneda2_nombre varchar(6) as (concat(cast((moneda2 div 10) as char(4)), '/', cast((moneda2 mod 10) as char(1)))),
    factor_actualizacion decimal(7,6) not null,
    primary key (moneda1, moneda2)
);

-- ver para que se esta usando
create table caso_excepcional (
    codigo varchar(5) not null,
    nombre varchar(500) not null,
    factor decimal(4,2) not null,
    primary key (codigo)
);

create table clase_definicion (
    cod_clase varchar(5) not null,
    descripcion varchar(100) not null,
    tipo varchar(4) not null check (tipo in ('GALP','OBCI','OBCO','COTR')) 
         comment 'GALP (galpones), OBCI (obras civiles), OBCO (obras complementarias), COTR (construcciones tradicionales)',
    unidad varchar(2) not null check (unidad in ('m2','m3')),
    primary key (cod_clase)
);

create table comuna (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    cod_direccion_regional varchar(5) not null,
    primary key (codigo)
);

create table comuna_proceso (
    cod_comuna varchar(5) not null,
    procesar int,
    primary key (cod_comuna)
);

create table rol_proceso (
    rol varchar(15) not null,
    procesar int,
    primary key (rol)
);

create table condicion_construccion (
    codigo varchar(5) not null,
    nombre varchar(50),
    factor decimal(4,2) not null,
    primary key (codigo)
);

create table destino (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    primary key (codigo)
);

create table direccion_regional (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    orden decimal(2),
    primary key (codigo)
);

create table exencion (
    codigo varchar(5) not null,
    nombre varchar(50) null,
    factor decimal(4,2) not null,
    exencion_dfl2 decimal(1,0) not null, 
    primary key (codigo)
);

create table log (
    id mediumint not null auto_increment,
    id_proceso mediumint,
    fecha timestamp(6) not null default current_timestamp(6),
    texto varchar(1000),
    primary key (id)
);

create table rol_cambio_comuna (
    rol_cnp varchar(15) not null,
    cod_comuna_cnp varchar(5) not null,
    manzana_cnp varchar(5) not null,
    num_predio_cnp varchar(5) not null,
    rol_actual varchar(15) not null,
    cod_comuna_actual varchar(5) not null,
    manzana_actual varchar(5) not null,
    num_predio_actual varchar(5) not null,
    primary key (rol_cnp)
);

alter table rol_cambio_comuna add index idx_rcc_ractual(rol_actual);
alter table rol_cambio_comuna add index idx_rcc_rcnp(cod_comuna_cnp, manzana_cnp, num_predio_cnp);

alter table comuna_proceso 
 add constraint fk_comuna_proceso
    foreign key (cod_comuna) 
    references comuna (codigo) 
    on delete no action on update no action;
