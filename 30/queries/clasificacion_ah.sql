create table av30_muestras.ah as
select cod_comuna,
       cod_ah
  from av30_param_terreno.valor_terreno
 where id_param = 387;

alter table av30_muestras.ah add primary key (cod_comuna, cod_ah);

alter table av30_muestras.ah add num_fa_altos int;
alter table av30_muestras.ah add num_fa_bajos int;
alter table av30_muestras.ah add num_individuales_fa_altos int;
alter table av30_muestras.ah add num_individuales_fa_bajos int;
alter table av30_muestras.ah add num_copropiedades_fa_altos int;
alter table av30_muestras.ah add num_copropiedades_fa_bajos int;
alter table av30_muestras.ah add num_padres_fa_altos int;
alter table av30_muestras.ah add num_padres_fa_bajos int;
alter table av30_muestras.ah add num_bienes_comunes int;
alter table av30_muestras.ah add num_predios_individuales int;
alter table av30_muestras.ah add num_predios_3_o_mas_pisos int;
alter table av30_muestras.ah add num_predios_hasta_2_pisos int;
alter table av30_muestras.ah add num_predios int;
alter table av30_muestras.ah add clasificacion varchar(100);

create table av30_muestras.clasificacion_predio (
       rol varchar(15),
       tipo varchar(5),
       tiene_bien_comun int,
       piso_maximo int,
       cod_comuna varchar(5),
       tiene_fa_bajos int,
       tiene_fa_altos int,
       bc_tiene_fa_bajos int,
       bc_tiene_fa_altos int,
       hijo_tiene_fa_bajos int,
       hijo_tiene_fa_altos int,
       primary key(rol)
);

create table av30_muestras.predio_ah (
       rol varchar(15) not null,
       tipo varchar(5) not null,
       cod_comuna varchar(5) not null,
       cod_ah varchar(6) not null,
       dueno_ah varchar(2),
       primary key(rol, cod_ah)
);

alter table av30_muestras.predio_ah add index idx_prah_cmah(cod_comuna, cod_ah);

update av30_muestras.ah ah
  join (
select t.cod_comuna,
       t.cod_ah,
       count(*) cnt
  from (
select distinct 
       p.rol,
       p.cod_comuna,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
       and l.factor_altura < 1
 where s.simulacion = 0) t
 group by 1, 2) f on f.cod_comuna = ah.cod_comuna
                 and f.cod_ah = ah.cod_ah
   set ah.num_fa_bajos = f.cnt;

update av30_muestras.ah ah
  join (
select t.cod_comuna,
       t.cod_ah,
       count(*) cnt
  from (
select distinct 
       p.rol,
       p.cod_comuna,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
       and l.factor_altura > 1
 where s.simulacion = 0) t
 group by 1, 2) f on f.cod_comuna = ah.cod_comuna
                 and f.cod_ah = ah.cod_ah
   set ah.num_fa_altos = f.cnt;

update av30_muestras.ah ah
  join (
select t.cod_comuna,
       t.cod_ah,
       count(*) cnt
  from (
select distinct
       p.rol,
       p.cod_comuna,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo = 'BC' 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0) t
 group by 1, 2) bc on bc.cod_comuna = ah.cod_comuna
                  and bc.cod_ah = ah.cod_ah
   set ah.num_bienes_comunes = bc.cnt;

update av30_muestras.ah ah
  join (
select t.cod_comuna,
       t.cod_ah,
       count(*) cnt
  from (
select distinct
       p.rol,
       p.cod_comuna,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0) t
 group by 1, 2) p on p.cod_comuna = ah.cod_comuna
                 and p.cod_ah = ah.cod_ah
   set ah.num_predios_individuales = p.cnt;

update av30_muestras.ah ah
  join (
select t.cod_comuna,
       t.cod_ah,
       count(*) cnt
  from (
select distinct
       p.rol,
       p.cod_comuna,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('BC', 'RI', 'RP')
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0) t
 group by 1, 2) p on p.cod_comuna = ah.cod_comuna
                 and p.cod_ah = ah.cod_ah
   set ah.num_predios = p.cnt;

update av30_muestras.ah ah
  join (
select t.cod_comuna,
       t.cod_ah,
       count(*) cnt
  from (
select distinct
       p.rol,
       p.cod_comuna,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.piso_maximo >= 3
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0) t
 group by 1, 2) p on p.cod_comuna = ah.cod_comuna
                 and p.cod_ah = ah.cod_ah
   set ah.num_predios_3_o_mas_pisos = p.cnt;

update av30_muestras.ah ah
  join (
select t.cod_comuna,
       t.cod_ah,
       count(*) cnt
  from (
select distinct
       p.rol,
       p.cod_comuna,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and coalesce(p.piso_maximo, 1) <= 2
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0) t
 group by 1, 2) p on p.cod_comuna = ah.cod_comuna
                 and p.cod_ah = ah.cod_ah
   set ah.num_predios_hasta_2_pisos = p.cnt;

-- clasificacion Rodrigo
create table av30_muestras.caracterizacion_ah(
    cmn_ah varchar(20) not null,
    cod_comuna varchar(5),
    cod_ah varchar(6),
    clasificacion int,
    roles_total int,
    fact_igual_1 int,
    fact_menor_1 int,
    fact_mayor_1 int,
    unidades_en_bc int,
    unidades_no_en_bc int,
    bcc_mas_3_pisos int,
    bcc_hasta_2_pisos int,
    muest_roles int,
    muest_fact_igual_1 int,
    muest_fact_menor_1 int,
    muest_fact_mayor_1 int,
    muest_bc_mas_3_pisos int,
    muest_bc_hasta_2_pisos int,
    ah_con_bcs varchar(20),
    ah_mixta varchar(20),
    exclusivo_bc varchar(20),
    primary key (cmn_ah)
);

alter table av30_muestras.caracterizacion_ah add index idx_cah(cod_comuna, cod_ah);

load data infile '/Users/Shared/caracterizacion_ah.csv'
into table av30_muestras.caracterizacion_ah
character set latin1
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    cmn_ah,
    clasificacion,
    roles_total,
    fact_igual_1,
    fact_menor_1,
    fact_mayor_1,
    unidades_en_bc,
    unidades_no_en_bc,
    bcc_mas_3_pisos,
    bcc_hasta_2_pisos,
    muest_roles,
    muest_fact_igual_1,
    muest_fact_menor_1,
    muest_fact_mayor_1,
    muest_bc_mas_3_pisos,
    muest_bc_hasta_2_pisos,
    ah_con_bcs,
    ah_mixta,
    exclusivo_bc
);

create table av30_muestras.ah_con_predios as
select distinct p.cod_comuna, l.cod_ah
  from av30_catastro.predio p 
  join av30_catastro.linea l 
        on l.id_catastro = 12 
       and l.tipo_terreno = 1 
       and l.rol = p.rol
 where p.id_catastro = 12;

create table av30_muestras.ah_con_predios_sin_vut as
select ap.cod_comuna, ap.cod_ah
  from av30_muestras.ah_con_predios ap
  left join av30_muestras.ah ah 
        on ah.cod_comuna = ap.cod_comuna
       and ah.cod_ah = ap.cod_ah
 where ah.cod_ah is null;

create table av30_muestras.ah_adic_rodrigo as
select ap.cod_comuna, ap.cod_ah
  from av30_muestras.caracterizacion_ah ap
  left join av30_muestras.ah ah 
        on ah.cod_comuna = ap.cod_comuna
       and ah.cod_ah = ap.cod_ah
 where ah.cod_ah is null;

insert into av30_muestras.ah(
       cod_comuna,
       cod_ah,
       clasificacion
)
select ah0.cod_comuna,
       ah0.cod_ah,
       'faltaban'
  from av30_muestras.ah_adic_rodrigo ah0
  join av30_muestras.ah_con_predios ahp
        on ahp.cod_comuna = ah0.cod_comuna
       and ahp.cod_ah = ah0.cod_ah
 where ah0.cod_ah is not null;

-- predios con lineas en diferentes AH
select rol,
       count(*)
  from (
select distinct
       p.rol,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0) t
 group by 1
having count(*) > 1
 order by 1;

-- numero de predios por tipo con lineas en mas de una AH
select tipo,
       count(*),
       sum(cnt)
  from (
select rol,
       tipo,
       count(*) cnt
  from (
select distinct
       p.rol,
       p.tipo,
       l.cod_ah
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0) t
 group by 1, 2
having count(*) > 1) x
 group by 1
 order by 1;

-- resultado:
-- bienes comunes:  9 (  18 AH)
-- hijos:          22 (  46 AH)
-- individuales:  566 (1154 AH) ??

insert into av30_muestras.clasificacion_predio (
       rol,
       tipo,
       piso_maximo,
       cod_comuna,
       tiene_fa_bajos,
       tiene_fa_altos,
       bc_tiene_fa_bajos,
       bc_tiene_fa_altos,
       hijo_tiene_fa_bajos,
       hijo_tiene_fa_altos)
select p.rol,
       p.tipo,
       p.piso_maximo,
       p.cod_comuna,
       0,
       0,
       0,
       0,
       0,
       0
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
 where s.simulacion = 0;

insert into av30_muestras.predio_ah (
       rol,
       cod_ah,
       dueno_ah) 
select distinct
       p.rol,
       l.cod_ah,
       'P'
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
       and l.cod_ah is not null
 where s.simulacion = 0;

insert into av30_muestras.predio_ah (
       rol,
       cod_ah,
       dueno_ah) 
select distinct
       p.rol,
       l.cod_ah,
       'BC'
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro 
       and bc.rol_predio = p.rol 
  join av30_catastro.predio pbc 
        on pbc.id_catastro = s.id_catastro 
       and pbc.rol = bc.rol_bien_comun 
       and pbc.tipo = 'BC'     
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = pbc.rol
       and l.tipo_terreno = 1
       and l.cod_ah is not null
  left join av30_muestras.predio_ah pah
        on pah.rol = p.rol 
       and pah.cod_ah = l.cod_ah 
 where s.simulacion = 0
   and pah.rol is null;

insert into av30_muestras.predio_ah (
       rol,
       cod_ah,
       dueno_ah) 
select distinct
       p.rol,
       l.cod_ah,
       'H'
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo = 'RP'
  join av30_catastro.predio h
        on h.id_catastro = s.id_catastro 
       and h.rol_padre = p.rol
       and h.tipo = 'PA'     
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = h.rol
       and l.tipo_terreno = 1
       and l.cod_ah is not null
  left join av30_muestras.predio_ah pah
        on pah.rol = p.rol 
       and pah.cod_ah = l.cod_ah 
 where s.simulacion = 0
   and pah.rol is null;

update av30_muestras.clasificacion_predio cp
   set cp.tiene_fa_bajos = 1
 where exists(
select 1
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = cp.rol
       and l.tipo_terreno = 1
       and l.factor_altura < 1
 where s.simulacion = 0);

update av30_muestras.clasificacion_predio cp
   set cp.tiene_fa_altos = 1
 where exists(
select 1
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = cp.rol
       and l.tipo_terreno = 1
       and l.factor_altura > 1
 where s.simulacion = 0);

update av30_muestras.clasificacion_predio cp
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = cp.rol 
       and p.tiene_bien_comun = 1 
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
       and bc.rol_predio = cp.rol
  join av30_muestras.clasificacion_predio cpbc 
        on cpbc.rol = bc.rol_bien_comun
       and cpbc.tipo = 'BC'
       and cpbc.tiene_fa_bajos = 1
   set cp.bc_tiene_fa_bajos = 1;

update av30_muestras.clasificacion_predio cp
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = cp.rol 
       and p.tiene_bien_comun = 1 
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
       and bc.rol_predio = cp.rol
  join av30_muestras.clasificacion_predio cpbc 
        on cpbc.rol = bc.rol_bien_comun
       and cpbc.tipo = 'BC'
       and cpbc.tiene_fa_altos = 1
   set cp.bc_tiene_fa_altos = 1;

update av30_muestras.clasificacion_predio cp
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_catastro.predio h
        on h.id_catastro = s.id_catastro
       and h.rol_padre = cp.rol
       and h.tipo = 'PA'
  join av30_muestras.clasificacion_predio cph
        on cph.rol = h.rol
       and cph.tiene_fa_bajos = 1
   set cp.hijo_tiene_fa_bajos = 1
 where cp.tipo = 'RP';

update av30_muestras.clasificacion_predio cp
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_catastro.predio h
        on h.id_catastro = s.id_catastro
       and h.rol_padre = cp.rol
       and h.tipo = 'PA'
  join av30_muestras.clasificacion_predio cph
        on cph.rol = h.rol
       and cph.tiene_fa_altos = 1
   set cp.hijo_tiene_fa_altos = 1
 where cp.tipo = 'RP';

update av30_muestras.ah ah
  join (
select cp.cod_comuna,
       pah.cod_ah,
       count(*) num_predios,
       sum(greatest(1,
           coalesce(cp.tiene_fa_bajos, 0) + 
           coalesce(cp.bc_tiene_fa_bajos, 0) + 
           coalesce(cp.hijo_tiene_fa_bajos, 0))) cnt_fa_bajos,
       sum(greatest(1,
           coalesce(cp.tiene_fa_altos, 0) + 
           coalesce(cp.bc_tiene_fa_altos, 0) + 
           coalesce(cp.hijo_tiene_fa_altos, 0))) cnt_fa_altos
  from av30_muestras.clasificacion_predio cp
  join av30_muestras.predio_ah pah 
        on pah.rol = cp.rol
 where cp.tipo in ('RI', 'RP')
 group by 1, 2) t on t.cod_comuna = ah.cod_comuna and t.cod_ah = ah.cod_ah
   set ah.num_predios = t.num_predios,
       ah.num_fa_bajos = t.cnt_fa_bajos,
       ah.num_fa_altos = t.cnt_fa_altos;

update av30_muestras.clasificacion_predio cp
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = cp.rol
       and p.piso_maximo >= 3
   set cp.tiene_3_o_mas_pisos = 1; 

create table av30_muestras.clasificacion_ah as
select ah.cod_comuna,
       ah.cod_ah,
       count(*) as num_predios,
       sum(coalesce(cp.tiene_bien_comun, 0)) num_copropiedades,
       sum(coalesce(cp.tiene_fa_bajos, 0)) num_predios_individuales_fa_bajos,
       sum(coalesce(cp.tiene_fa_altos, 0)) num_predios_individuales_fa_altos,
       sum(coalesce(cp.bc_tiene_fa_bajos, 0)) num_copropiedades_fa_bajos,
       sum(coalesce(cp.bc_tiene_fa_altos, 0)) num_copropiedades_fa_altos,
       sum(coalesce(cp.hijo_tiene_fa_bajos, 0)) num_padres_fa_bajos,
       sum(coalesce(cp.hijo_tiene_fa_altos, 0)) num_padres_fa_altos,
       sum(cp.tiene_hasta_2_pisos) num_predios_hasta_2_pisos,
       sum(cp.tiene_3_o_mas_pisos) num_predios_3_o_mas_pisos
  from av30_muestras.clasificacion_predio cp
  join av30_muestras.predio_ah pah 
        on pah.rol = cp.rol
  join av30_muestras.ah ah
        on ah.cod_comuna = pah.cod_comuna
       and ah.cod_ah = pah.cod_ah 
 where cp.tipo in ('RI', 'RP')
 group by 1, 2;

alter table av30_muestras.clasificacion_ah add cod_clasificacion int;
alter table av30_muestras.clasificacion_ah add clasificacion varchar(100);
alter table av30_muestras.clasificacion_ah
  add num_predios_fa_bajos int as (num_predios_individuales_fa_bajos 
                                 + num_copropiedades_fa_bajos 
                                 + num_padres_fa_bajos);
alter table av30_muestras.clasificacion_ah
  add num_predios_fa_altos int as (num_predios_individuales_fa_altos 
                                 + num_copropiedades_fa_altos 
                                 + num_padres_fa_altos);

update av30_muestras.clasificacion_ah
   set cod_clasificacion = 1,
       clasificacion = 'solo FA > 1'
 where num_predios_fa_altos > 0
   and num_predios_fa_bajos = 0;

update av30_muestras.clasificacion_ah
   set cod_clasificacion = 2,
       clasificacion = 'solo FA < 1'
 where num_predios_fa_bajos > 0
   and num_predios_fa_altos = 0;

update av30_muestras.clasificacion_ah
   set cod_clasificacion = 3,
       clasificacion = 'FA mixtos'
 where num_predios_fa_bajos > 0
   and num_predios_fa_altos > 0;

update av30_muestras.clasificacion_ah
   set cod_clasificacion = 4,
       clasificacion = 'solo BC, 3+ pisos'
 where cod_clasificacion is null
   and num_predios = num_copropiedades
   and num_predios_3_o_mas_pisos > 0
   and num_predios_hasta_2_pisos = 0;

update av30_muestras.clasificacion_ah
   set cod_clasificacion = 5,
       clasificacion = 'solo BC, otros casos'
 where cod_clasificacion is null
   and num_predios = num_copropiedades;

update av30_muestras.clasificacion_ah
   set cod_clasificacion = 8,
       clasificacion = 'sin FA, solo individuales'
 where cod_clasificacion is null
   and num_copropiedades = 0;

update av30_muestras.clasificacion_ah
   set cod_clasificacion = 7,
       clasificacion = 'sin FA, mixtos'
 where cod_clasificacion is null;

select sum(num_predios),
       sum(num_predios_individuales_fa_bajos),
       sum(num_predios_individuales_fa_altos),
       sum(num_copropiedades_fa_bajos),
       sum(num_copropiedades_fa_altos),
       sum(num_padres_fa_bajos),
       sum(num_padres_fa_altos),
       sum(num_predios_hasta_2_pisos),
       sum(num_predios_3_o_mas_pisos)
  from av30_muestras.clasificacion_ah;

-- determina repeticiones de roles en av30_muestras.predio_ah
select count(*),
       sum(cnt)
  from (
select rol, count(*) cnt
  from av30_muestras.predio_ah
 group by 1
having count(*) > 1) t;

-- predios que no estan en predio_ah
select count(*)
  from av30_muestras.clasificacion_predio cp
  left join av30_muestras.predio_ah pah on pah.rol = cp.rol
 where pah.rol is null; 

create table av30_muestras.predio_ah_faltan as
select p.rol,
       p.tipo,
       p.tiene_bien_comun
  from av30_catastro.predio p
  left join av30_muestras.predio_ah pah on pah.rol = p.rol
 where p.id_catastro = 12
   and pah.rol is null;

alter table av30_muestras.predio_ah_faltan
  add primary key (rol);
 
update av30_muestras.predio_ah pah
  join av30_catastro.predio p on p.id_catastro = 12 and p.rol = pah.rol
   set pah.tipo = p.tipo,
       pah.cod_comuna = p.cod_comuna;

select cod_comuna,
       cod_ah,
       cod_clasificacion,
       clasificacion,
       num_predios,
       num_copropiedades,
       num_predios_hasta_2_pisos,
       num_predios_3_o_mas_pisos,
       num_predios_fa_bajos,
       num_predios_fa_altos
  from av30_muestras.clasificacion_ah
 order by cod_comuna,
       cod_ah
  into outfile '/Users/Shared/clasificacion_ah.csv' 
fields terminated by ';' 
 lines terminated by '\n';

alter table av30_muestras.clasificacion_predio
  add num_predios_fa_bajos int as (num_predios_individuales_fa_bajos 
                                 + num_copropiedades_fa_bajos 
                                 + num_padres_fa_bajos);
alter table av30_muestras.clasificacion_predio
  add num_predios_fa_altos int as (num_predios_individuales_fa_altos 
                                 + num_copropiedades_fa_altos 
                                 + num_padres_fa_altos);

select count(*) from av30_muestras.clasificacion_ah;                            --    14.013
select count(*) from av30_muestras.caracterizacion_ah where cod_ah is not null; --    13.936
select count(*) from av30_muestras.clasificacion_ah clah
                left join av30_muestras.caracterizacion_ah caah 
                      on caah.cod_ah is not null
                     and caah.cod_comuna = clah.cod_comuna
                     and caah.cod_ah = clah.cod_ah 
               where caah.cod_comuna is null;                                   --        77    
select sum(num_predios) from av30_muestras.clasificacion_ah;                    -- 8.258.718
select sum(roles_total) from av30_muestras.caracterizacion_ah
					   where cod_ah is not null;                                -- 7.838.911

create table av30_muestras.caracterizacion_ah_faltan as
select clah.cod_comuna,
       clah.cod_ah
  from av30_muestras.clasificacion_ah clah
  left join av30_muestras.caracterizacion_ah caah 
        on caah.cod_ah is not null
       and caah.cod_comuna = clah.cod_comuna
       and caah.cod_ah = clah.cod_ah 
 where caah.cod_comuna is null;

select p.rol,
       p.cod_comuna,
       pah.cod_ah,
       case p.tipo
            when 'RI' then 'predio individual'
            when 'RP' then 'predio padre'
            else ''
       end tipo,     
       coalesce(p.tiene_bien_comun, 0) tiene_bien_comun,
       coalesce(p.piso_maximo, 1) piso_maximo,
       case when coalesce(tiene_fa_bajos, 0)
               + coalesce(bc_tiene_fa_bajos, 0)
               + coalesce(hijo_tiene_fa_bajos, 0)
               > 0
			then 1
            else 0
 		end tiene_fa_menor_1,
       case when coalesce(tiene_fa_altos, 0)
               + coalesce(bc_tiene_fa_altos, 0)
               + coalesce(hijo_tiene_fa_altos, 0)
               > 0
			then 1
            else 0
 		end tiene_fa_mayor_1
  from av30_muestras.clasificacion_predio p
  join av30_muestras.predio_ah pah
        on pah.rol = p.rol
 where p.tipo in ('RI', 'RP')
 order by 1, 3
  into outfile '/Users/Shared/clasificacion_predios.csv' 
fields terminated by ';' 
 lines terminated by '\n';
