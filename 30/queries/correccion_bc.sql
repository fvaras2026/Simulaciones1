-- create table av30_stage.bien_comun_2 (
create table av30_stage.bien_comun_correcciones (
    eac varchar(10),
    cmn_cnp varchar(5),
    comuna varchar(5) as (lpad(cmn_cnp, 5, '0')),
    mnz_cnp varchar(5),
    manzana varchar(5) as (lpad(mnz_cnp, 5, '0')),
    prd_cnp varchar(5),
    predio varchar(5) as (lpad(prd_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    cmn_bc_cnp varchar(5),
    comuna_bc varchar(5) as (lpad(cmn_bc_cnp, 5, '0')),
    mnz_bc_cnp varchar(5),
    manzana_bc varchar(5) as (lpad(mnz_bc_cnp, 5, '0')),
    prd_bc_cnp varchar(5),
    predio_bc varchar(5) as (lpad(prd_bc_cnp, 5, '0')),
    rol_bc varchar(15) as (concat(comuna_bc, manzana_bc, predio_bc)),
    factor_prorrateo decimal(8,6),
    pos varchar(1),
    fecha_carga_dw datetime,
    periodo mediumint
);

alter table av30_stage.bien_comun_correcciones add index idx_stgbcm2_eac(eac);
alter table av30_stage.bien_comun_correcciones add index idx_stgbcm2_rol(rol, eac);
alter table av30_stage.bien_comun_correcciones add index idx_stgbcm2_rbc(rol, rol_bc);
alter table av30_stage.bien_comun_correcciones add index idx_stgbcm2_rbc2(eac, rol, rol_bc);
 
load data infile '/Users/Shared/BR_PARTIC_BCS.TXT'
into table av30_stage.bien_comun_correcciones
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
(eac,
 cmn_cnp,
 mnz_cnp,
 prd_cnp,
 cmn_bc_cnp,
 mnz_bc_cnp,
 prd_bc_cnp,
 factor_prorrateo,
 @pos,
 @periodo);

alter table av30_catastro.bien_comun add factor_prorrateo_bak decimal(8,6);

update av30_catastro.bien_comun bc 
  join av30_catastro.predio b
        on b.id_catastro = bc.id_catastro
       and b.rol = bc.rol_bien_comun
       and b.tipo = 'BC'
  join av30_catastro.predio p
        on p.id_catastro = bc.id_catastro 
       and p.rol = bc.rol_predio
       and p.tiene_bien_comun = 1 
  join av30_stage.bien_comun_correcciones bc2
        on bc2.eac = p.eac_base
       and bc2.rol_bc = bc.rol_bien_comun
       and bc2.rol = bc.rol_predio
       and bc2.factor_prorrateo <> bc.factor_prorrateo
   set bc.factor_prorrateo_bak = bc.factor_prorrateo,
       bc.factor_prorrateo = bc2.factor_prorrateo
 where bc.id_catastro = 14;

-- verificacion de correcciones

select *
  from av30_catastro.bien_comun
 where id_catastro = 14
   and rol_predio = '022010106500096'
   and rol_bien_comun = '022010106590064';

select *
  from av30_catastro.bien_comun
 where id_catastro = 14
   and rol_predio = '012010028300110'
   and rol_bien_comun = '012010028390025';

-- 12/01/2026

create table av30_stage.bc_correcciones (
    eac varchar(10) not null,
    comuna varchar(5) not null,
    rol varchar(15) not null,
    rol_bc varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (eac, rol, rol_bc)
);

alter table av30_stage.bc_correcciones add index idx_stgbcc_eac(comuna);

insert into av30_stage.bc_correcciones(
       eac,
       comuna,
       rol,
       rol_bc,
       factor_prorrateo
)
select eac,
       comuna,
       rol,
       rol_bc,
       factor_prorrateo
  from av30_stage.bien_comun_correcciones
 where eac in ('14', '15');
