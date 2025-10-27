-- 14/08/2025:

update av30_simulacion.exenciones_y_tasas et
   set monto_cambio_tasa = 169144585
 where id_proceso = 23;

update av30_simulacion.exenciones_y_tasas
   set monto_cambio_tasa_vigente =
           monto_cambio_tasa * avaluo_habitacional_vigente / avaluo_habitacional_simulacion
 where id_proceso = 23;

update av30_simulacion.exenciones_y_tasas
   set monto_cambio_tasa_vigente = 138303014
 where id_proceso > 23;

update av30_simulacion.exenciones_y_tasas
   set monto_cambio_tasa =
           monto_cambio_tasa_vigente * avaluo_habitacional_simulacion / avaluo_habitacional_vigente 
 where id_proceso > 23;

drop procedure if exists avaluo30.registra_tasas;

alter table av30_proceso.param_proceso 
    change column monto_tasa_baja monto_cambio_tasa decimal(20,0),
    change column moneda_monto_tasa_baja moneda_monto_cambio_tasa decimal(5,0);

alter table av30_proceso.proceso 
    drop column monto_tasa_baja,
    drop column monto_tasa_baja_con_variacion,
    drop column monto_tasa_baja_con_ipc,
    drop column monto_exencion,
    drop column monto_exencion_con_variacion,
    drop column monto_exencion_con_ipc,
    drop column variacion_avaluo_no_futuro;

alter table av30_proceso.proceso 
    change column moneda_construccion z_moneda_construccion decimal(5,0),
    change column moneda_terreno z_moneda_terreno decimal(5,0),
    change column avaluo_vigente z_avaluo_vigente decimal(20,0),
    change column avaluo_simulado z_avaluo_simulado decimal(20,0),
    change column monto_exencion_base z_monto_exencion_base decimal(20,0),
    change column monto_exencion_ext z_monto_exencion_ext decimal(20,0),
    change column monto_tasa_baja_base z_monto_tasa_baja_base decimal(20,0),
    change column monto_tasa_baja_ext z_monto_tasa_baja_ext decimal(20,0);

alter table av30_proceso.param_proceso 
    add monto_exencion_vigente decimal(20,0),
    add monto_cambio_tasa_vigente decimal(20,0),
    add tasa_agricola decimal(5,3),
    add tasa_habitacional_tramo1 decimal(5,3),
    add tasa_habitacional_tramo2 decimal(5,3),
    add tasa_no_habitacional decimal(5,3);

alter table av30_proceso.param_proceso 
    add calcula_monto_exencion decimal(1,0) not null default 0;

-- 18/08/2025:

-- avaluo
select p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       p.piso_maximo,
       m.valor avaluo_muestra,
       round(coalesce(a.avaluo_terreno, 0) / 30996.73, 4) avaluo_terreno_sim0,
       round(coalesce(a.avaluo_bienes_comunes_terreno, 0) / 30996.73, 4) avaluo_terreno_bc_sim0,
       round(coalesce(a.avaluo_construccion, 0) / 30996.73, 4) avaluo_construccion_sim0,
       round(coalesce(a.avaluo_bienes_comunes_construccion, 0) / 30996.73, 4) avaluo_construccion_bc_sim0,
       round(coalesce(a.avaluo, 0) / 30996.73, 4) avaluo_total_sim0
  from av30_muestras.muestra m
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = m.rol
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 1
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol 
 order by 1, 2, 3
  into outfile '/Users/Shared/muestras_avaluo.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- datos terreno: usamos sim 1 (para tener valores unitarios estandarizados)
select p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       l.num_linea,
       l.cod_ah,
       l.superficie,
       round(v.valor / 30996.73, 6) as valor_unitario_uf,
       t.factor_corrector_terreno,
       t.factor_guia_terreno,
       round(a.avaluo / 30996.73, 6) as avaluo_uf
  from av30_muestras.muestra m
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 1
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = m.rol
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id 
       and t.rol = p.rol
       and t.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_param_terreno.valor_terreno v 
        on v.id_param = s.id_param_valor_terreno
       and v.cod_comuna = p.cod_comuna
       and v.cod_ah = l.cod_ah
 order by 1, 2, 3, 5
  into outfile '/Users/Shared/muestras_terreno.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select bc.rol_predio,
       bc.rol_bien_comun,
       bc.factor_prorrateo
  from av30_muestras.muestra m
  join av30_catastro.predio cp
        on cp.id_catastro = 12
       and cp.rol = m.rol
       and cp.tipo in ('RI', 'RP')
       and cp.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_predio = cp.rol
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = bc.rol_bien_comun
       and p.tipo = 'BC'
 order by 1
  into outfile '/Users/Shared/muestras_prorrateo_bien_comun.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       round(coalesce(a.avaluo_terreno, 0) / 30996.73, 4) avaluo_terreno_sim0,
       round(coalesce(a.avaluo_construccion, 0) / 30996.73, 4) avaluo_construccion_sim0,
       round(coalesce(a.avaluo, 0) / 30996.73, 4) avaluo_total_sim0
  from (
select distinct bc.rol_bien_comun rol  
  from av30_muestras.muestra m
  join av30_catastro.predio cp
        on cp.id_catastro = 12
       and cp.rol = m.rol
       and cp.tipo in ('RI', 'RP')
       and cp.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_predio = cp.rol) bc
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = bc.rol
       and p.tipo = 'BC'
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 1
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol
 order by 1, 2, 3
  into outfile '/Users/Shared/muestras_avaluo_bc.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 19/08/2025:

-- revision de cuota neta
select p.rol,
       p.eac_base,
       p.cod_destino,
       s.simulacion,
       et.exencion_habitacional,
       et.monto_cambio_tasa,
       th1.tasa,
       th2.tasa,
       tnh.tasa,
       a.avaluo,
       e.avaluo_exento,
       c.cuota_semestral
  from av30_proceso.proceso s
  join av30_simulacion.exenciones_y_tasas et
        on et.id_proceso = s.id
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  left join av30_simulacion.tasas_eac th1
        on p.cod_destino = 'H' 
       and th1.id_proceso = s.id
       and th1.eac = p.eac_base 
       and th1.cod_destino = 'H'
       and th1.avaluo_hasta is not null
  left join av30_simulacion.tasas_eac th2
        on p.cod_destino = 'H' 
       and th2.id_proceso = s.id
       and th2.eac = p.eac_base 
       and th2.cod_destino = 'H'
       and th2.avaluo_hasta is null
  left join av30_simulacion.tasas_eac tnh
        on p.cod_destino <> 'H' 
       and tnh.eac = p.eac_base 
       and tnh.id_proceso = s.id
       and tnh.cod_destino = '*'
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id
       and e.rol = p.rol 
  join av30_simulacion.cuota_sag c
        on c.id_proceso = s.id
       and c.rol = p.rol 
 where s.simulacion between 15 and 16
   and a.rol in ('011010001100006',
                 '011010001100011',
                 '011010002200010',
                 '011010004300084',
                 '011010005900034'
                 )
 order by 1, 2;

 -- 21/08/2025:

alter table av30_proceso.proceso add rol varchar(15);
alter table av30_proceso.proceso add cod_comuna varchar(5);
alter table av30_proceso.proceso add id_conjunto_predios mediumint;

-- 25/08/2025:

alter table av30_simulacion.cp_conjunto_predios 
      add id_catastro mediumint;
alter table av30_simulacion.cp_conjunto_predios 
      add foreign key fk_copr_ctst(id_catastro) 
          references av30_catastro.catastro(id);

update av30_simulacion.cp_conjunto_predios 
   set id_catastro = 12;

alter table av30_simulacion.cp_conjunto_predios 
      change id_catastro id_catastro mediumint not null;

-- 26/08/2025:

-- 34.941 BC
-- 34.641 estan en av30_catastro.bien_comun
create table av30_catastro.pisos_bien_comun as
select b.rol,
       max(l.numero_piso) num_pisos
  from av30_catastro.catastro c
  join av30_catastro.predio b
        on b.id_catastro = c.id 
       and b.tipo = 'BC' 
  /*
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = c.id
       and bc.rol_bien_comun = b.rol 
  join av30_catastro.predio p 
        on p.id_catastro = c.id 
       and ((p.rol = bc.rol_predio and p.tiene_bien_comun = 1)
            or p.rol = b.rol)
  */
  join av30_catastro.linea l
        on l.id_catastro = c.id 
       -- and l.rol = p.rol 
       and l.rol = b.rol 
       and l.tipo_construccion = 1
 where c.id = 23
 group by 1;

alter table av30_catastro.pisos_bien_comun add primary key (rol);

create table av30_catastro.dif_pisos_bien_comun as
select pbc.rol rol_bc,
       pbc.num_pisos,
       p.rol,
       p.piso_maximo
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id 
       and p.tiene_bien_comun = 1 
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = c.id 
       and bc.rol_predio = p.rol
  left join av30_catastro.pisos_bien_comun pbc 
        on pbc.rol = bc.rol_bien_comun
 where c.id = 23
   and coalesce(pbc.num_pisos, 1) <> coalesce(p.piso_maximo, 1)
 order by pbc.rol,
       p.rol;

alter table av30_catastro.dif_pisos_bien_comun add index idx_pbcm(rol_bc, rol);

-- 395.262 muestras con BC
-- 394.975 con av30_catastro.bien_comun
-- 394.972 con av30_catastro.bien_comun y predio BC
select p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       m.valor,
       p.superficie_terreno,
       p.superficie_construccion,
       p.cod_destino,
       p.piso_maximo,
       b1.rol rol_bc1,
       bc1.factor_prorrateo * 100 as bc1_porc_prorrateo,
       bc2.rol_bien_comun rol_bc2,
       bc2.factor_prorrateo * 100 as bc2_porc_prorrateo
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id
       and p.tiene_bien_comun = 1 
  join av30_muestras.muestra m
        on m.rol = p.rol
  join av30_catastro.bien_comun bc1 
        on bc1.id_catastro = c.id 
       and bc1.rol_predio = p.rol
  join av30_catastro.predio b1
        on b1.id_catastro = c.id
       and b1.tipo = 'BC'
       and b1.rol = bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc2
        on bc2.id_catastro = c.id 
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc0
        on bc0.id_catastro = c.id 
       and bc0.rol_predio = p.rol
       and bc0.rol_bien_comun < bc1.rol_bien_comun
 where c.id = 12
   and bc0.rol_bien_comun is null
 order by 1
  into outfile '/Users/Shared/muestras_bc.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 29/08/2025:

insert into av30_simulacion.cp_conjunto_predios(id_catastro, descripcion) values(12, 'optimizacion factor pisos, muestras filtradas');

load data infile 'E:/mysql-8.0.43-winx64/load/muestras_filtradas.csv' 
into table av30_simulacion.cp_predio
character set utf8
fields terminated by ';'
lines terminated by '\n' 
(
    rol
)
set id_conjunto_predios = 5;

alter table av30_simulacion.proceso_opt_factor_pisos
    add inicio datetime(3),
    add fin datetime(3),
    add duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000));

alter table av30_simulacion.iter_tune
    add inicio datetime(3),
    add fin datetime(3),
    add duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000));

alter table av30_simulacion.iter_tune_param
    add inicio datetime(3),
    add fin datetime(3),
    add duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000));

-- 01/09/2025
alter table av30_simulacion.cp_conjunto_predios
   add fecha_creacion datetime default current_timestamp;

alter table av30_catastro.predio add piso_maximo_bak decimal(3,0);

update av30_catastro.predio set piso_maximo_bak = piso_maximo;

-- corregimos piso maximo en BC's (5.066 BC con diferencias)
update av30_catastro.predio p
  join av30_catastro.pisos_bien_comun pb on pb.rol = p.rol
   set p.piso_maximo = pb.num_pisos
 where p.id_catastro = 12
   and coalesce(pb.num_pisos, 1) <> coalesce(p.piso_maximo, 1);

create table av30_catastro.pisos_copropiedad as
select p.rol,
       max(b.piso_maximo) piso_maximo
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id
       and p.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc
        on bc.id_catastro = c.id
       and bc.rol_predio = p.rol 
  join av30_catastro.predio b
        on b.id_catastro = c.id
       and b.rol = bc.rol_bien_comun 
 where c.id = 12
 group by 1;

alter table av30_catastro.pisos_copropiedad add primary key (rol);

-- 402.976 diferencias
update av30_catastro.predio p
  join av30_catastro.pisos_copropiedad pb on pb.rol = p.rol
   set p.piso_maximo = pb.piso_maximo
 where p.id_catastro = 12
   and coalesce(pb.piso_maximo, 1) <> coalesce(p.piso_maximo, 1);

create table av30_factor_pisos.ah_descartada as
select *
  from avaluo30.ah_descartada;

select cod_comuna,
       cod_ah,
       descripcion
  from av30_factor_pisos.ah_descartada ah
 order by 1, 2
  into outfile '/Users/Shared/ah_descartadas.csv' 
fields terminated by ';' 
 lines terminated by '\n';

create table av30_factor_pisos.predio_descartado as
select p.rol,
       p.tipo
  from av30_catastro.predio p
 where p.id_catastro = 12
   and exists (select 1
                 from av30_factor_pisos.ah_descartada a
                 join av30_catastro.linea l 
                       on l.id_catastro = 12
                      and l.rol = p.rol
                      and l.tipo_terreno = 1
                where a.cod_comuna = p.cod_comuna
                  and a.cod_ah = l.cod_ah);

alter table av30_factor_pisos.predio_descartado 
  add primary key (rol);

-- se agregan 227.993 copropiedades
insert into av30_factor_pisos.predio_descartado(
       rol,
       tipo
)
select distinct
       p.rol,
       p.tipo
  from av30_factor_pisos.predio_descartado d
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_bien_comun = d.rol
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = bc.rol_predio
       and p.tiene_bien_comun = 1
  left join av30_factor_pisos.predio_descartado pd
        on pd.rol = p.rol
 where d.tipo = 'BC'
   and pd.rol is null;

-- se agregan 22 padres
insert into av30_factor_pisos.predio_descartado(
       rol,
       tipo
)
select distinct
       p.rol,
       p.tipo
  from av30_factor_pisos.predio_descartado d
  join av30_catastro.predio h
        on h.id_catastro = 12
       and h.rol = d.rol
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = h.rol_padre
       and p.tipo = 'RP'
  left join av30_factor_pisos.predio_descartado pd
        on pd.rol = p.rol
 where d.tipo = 'PA'
   and pd.rol is null;

select p.rol,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       case p.tipo
           when 'BC' then 'bien comun'
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           when 'PA' then 'hijo'
       end as tipo
  from av30_factor_pisos.predio_descartado d
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = d.rol
 order by 1
  into outfile '/Users/Shared/predios_descartados.csv' 
fields terminated by ';' 
 lines terminated by '\n';

update av30_catastro.predio p
   set p.piso_maximo = (select max(l.numero_piso)
                          from av30_catastro.linea l
                         where l.id_catastro = 12
                           and l.rol = p.rol
                           and l.tipo_construccion = 1)
 where p.id_catastro = 12
   and p.tiene_bien_comun = 1
   and exists (select 1
                 from av30_catastro.linea l
                where l.id_catastro = 12
                  and l.rol = p.rol
                  and l.tipo_terreno = 1);

-- 02/09/2025

select rol,
       cod_comuna,
       manzana,
       num_predio,
       coalesce(piso_maximo, ''),
       coalesce(piso_maximo_bak, '')
  from av30_catastro.predio
 where id_catastro = 12 
   and coalesce(piso_maximo, 1) <> coalesce(piso_maximo_bak, 1)
 order by 1
 into outfile 'E:/mysql-8.0.43-winx64/load/dif_pisos.csv' 
fields terminated by ';' 
 lines terminated by '\n';

load data infile 'E:/mysql-8.0.43-winx64/load/predios_descartados.csv' 
into table av30_factor_pisos.predio_descartado
character set latin1
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows (
    rol,
    @comuna,
    @manzana,
    @predio,
    @tipo,
    @tiene_bc
);

insert into av30_simulacion.cp_conjunto_predios(
    id_catastro,
    descripcion
) values (
    12,
    'optimizacion factor pisos, muestras filtradas'
);

insert into av30_simulacion.cp_predio (
       id_conjunto_predios,
       rol
)
select 47,
       p.rol
  from av30_simulacion.cp_predio p
  left join av30_factor_pisos.predio_descartado d
        on d.rol = p.rol
 where p.id_conjunto_predios = 5
   and d.rol is null;

load data infile 'E:/mysql-8.0.43-winx64/load/parbcm_cobol.csv' 
into table av30_stage.bien_comun
character set latin1
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(eac,
 cmn_cnp,
 mnz_cnp,
 prd_cnp,
 cmn_bc_cnp,
 mnz_bc_cnp,
 prd_bc_cnp,
 factor_prorrateo);

-- calculo piso maximo (hay update's mas arriba, pendiente ordenar)

-- copropiedades sin terreno, BC con construccion, se asigna piso_maximo de BC
update av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_predio = p.rol 
  join av30_catastro.predio b
        on b.id_catastro = 12
       and b.rol = bc.rol_bien_comun
       and b.tipo = 'BC'
  left join av30_catastro.bien_comun bc0
        on bc0.id_catastro = 12
       and bc0.rol_predio = p.rol 
       and bc0.rol_bien_comun <> bc.rol_bien_comun 
  left join av30_catastro.predio b0
        on b0.id_catastro = 12
       and b0.rol = bc0.rol_bien_comun
       and b0.tipo = 'BC'
       and b0.piso_maximo > b.piso_maximo 
   set p.piso_maximo = b.piso_maximo
 where p.id_catastro = 12
   and p.tiene_bien_comun = 1
   and b.piso_maximo is not null
   and (p.piso_maximo is null or p.piso_maximo <> b.piso_maximo)
   and b0.rol is null
   and not exists (select 1
                     from av30_catastro.linea l
                    where l.id_catastro = 12
                      and l.rol = p.rol
                      and l.tipo_terreno = 1);

-- predios individuales
create table av30_catastro.pisos_predios_individuales as
select p.rol,
       p.piso_maximo,
       max(l.numero_piso) piso_maximo_calc
  from av30_catastro.predio p
  join av30_catastro.linea l 
        on l.id_catastro = 12
       and l.rol = p.rol
       and l.tipo_construccion = 1
       and l.numero_piso is not null
 where p.id_catastro = 12
   and p.tipo <> 'BC'
   and coalesce(p.tiene_bien_comun, 0) = 0
 group by 1, 2
having max(l.numero_piso) is not null
   and max(l.numero_piso) <> coalesce(p.piso_maximo, 1);

-- validaciones piso_maximo:

-- 1. bienes comunes
select p.rol,
       p.piso_maximo,
       max(l.numero_piso) piso_maximo_calc
  from av30_catastro.predio p
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = p.rol
       and l.tipo_construccion = 1
 where p.id_catastro = 12
   and p.tipo = 'BC'
 group by 1, 2
having max(l.numero_piso) is not null
   and max(l.numero_piso) <> coalesce(p.piso_maximo, 1);

-- 2. copropiedades con terreno
select p.rol,
       p.piso_maximo,
       max(l.numero_piso) piso_maximo_calc
  from av30_catastro.predio p
  left join av30_catastro.linea l 
        on l.id_catastro = 12
       and l.rol = p.rol
       and l.tipo_construccion = 1
       and l.numero_piso is not null
 where p.id_catastro = 12
   and p.tiene_bien_comun = 1
   and exists (select 1
                 from av30_catastro.linea l
                where l.id_catastro = 12
                  and l.rol = p.rol
                  and l.tipo_terreno = 1)
 group by 1, 2
having coalesce(max(l.numero_piso), 1) <> coalesce(p.piso_maximo, 1);

-- 3. copropiedades sin terreno
select p.rol,
       p.piso_maximo,
       max(l.numero_piso) piso_maximo_calc
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_predio = p.rol 
  join av30_catastro.predio b
        on b.id_catastro = 12
       and b.rol = bc.rol_bien_comun 
  left join av30_catastro.linea l 
        on l.id_catastro = 12
       and l.rol = b.rol
       and l.tipo_construccion = 1
       and l.numero_piso is not null
 where p.id_catastro = 12
   and p.tiene_bien_comun = 1
   and not exists (select 1
                     from av30_catastro.linea l
                    where l.id_catastro = 12
                      and l.rol = p.rol
                      and l.tipo_terreno = 1)
 group by 1, 2
-- ojo, nos basamos en bc.piso_maximo y es consistente,
-- pero hay BCs con piso_maximo no null que no tienen lineas de construccion,
-- estamos manteniendo esos datos 
having max(b.piso_maximo) is not null
   and max(b.piso_maximo) <> coalesce(p.piso_maximo, 1);

-- 4. predios individuales
select p.rol,
       p.piso_maximo,
       max(l.numero_piso) piso_maximo_calc
  from av30_catastro.predio p
  left join av30_catastro.linea l 
        on l.id_catastro = 12
       and l.rol = p.rol
       and l.tipo_construccion = 1
       and l.numero_piso is not null
 where p.id_catastro = 12
   and coalesce(p.tiene_bien_comun, 0) = 0
 group by 1, 2
-- ojo, nos basamos en bc.piso_maximo y es consistente,
-- pero hay BCs con piso_maximo no null que no tienen lineas de construccion,
-- estamos manteniendo esos datos 
having max(l.numero_piso) is not null
   and max(l.numero_piso) <> coalesce(p.piso_maximo, 1);

insert into av30_catastro.bien_comun(
       id_catastro,
       rol_predio,
       rol_bien_comun,
       factor_prorrateo
       )
select distinct
       p.id_catastro,
       p.rol,
       bc.rol_bc,
       bc.factor_prorrateo
  from av30_catastro.predio p
  join av30_stage.bien_comun bc
        on bc.rol = p.rol
       and bc.eac = p.eac_base
 where p.id_catastro = 12;

select codigo,
       nombre,
       factor
  from av30_general.condicion_construccion
 order by 1
 into outfile 'E:/mysql-8.0.43-winx64/load/condicion_especial_construccion.csv' 
fields terminated by ';' 
 lines terminated by '\n';

alter table av30_param_terreno.valor_terreno 
    add superficie_minima decimal(12),
    add superficie_maxima decimal(12);

-- 03/09/2025

load data infile 'E:/mysql-8.0.43-winx64/load/CRUCE_MAH_CART_DISTINTO_ver20250902.csv'
into table av30_param_terreno.ah_cartografia
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    @dr,
    @conara,
    @manzana,
    @predio,
    rol,
    @rol1,
    ah_mantenedor,
    ah_cartografia
);

-- agregamos los roles, omitiendo aquellos que estan mas de una vez en ah_cartografia
insert into av30_param_terreno.datos_terreno_predio(
       id_param,
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select distinct
       31877,
       d.rol,
       coalesce(a.ah_cartografia, d.cod_ah),
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_param_terreno.datos_terreno_predio d
  left join av30_param_terreno.ah_cartografia a
        on a.rol = d.rol
 where d.id_param = 31876
   and d.rol not in (select rol
                       from av30_param_terreno.ah_cartografia
                      group by rol
                     having count(*) > 1);

-- completamos con aquellos que estan 2 o mas veces en ah_cartografia, con dato de catastro
insert into av30_param_terreno.datos_terreno_predio(
       id_param,
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select 31877,
       d.rol,
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_param_terreno.datos_terreno_predio d
  left join av30_param_terreno.datos_terreno_predio d0 
        on d0.id_param = 31877
       and d0.rol = d.rol
 where d.id_param = 31876
   and d0.rol is null;

-- casos que vienen con rol actual
update av30_param_terreno.datos_terreno_predio d
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_cnp = d.rol
  join av30_param_terreno.ah_cartografia a
        on a.rol = rcc.rol_actual
   set d.cod_ah = a.ah_cartografia
 where d.id_param = 31877;

-- 04/09/2025

alter table av30_factor_pisos.optimizacion_num_pisos
   add num_predios int,
   add num_lineas_calidad1 int,
   add num_lineas_calidad2 int,
   add num_lineas_calidad3 int,
   add num_lineas_calidad4 int,
   add num_lineas_calidad5 int;

select p.rol,
       case p.tipo
           when 'RI' then 'individual' 
           when 'RP' then 'padre' 
           else ''
       end tipo
  from av30_factor_pisos.optimizacion o 
  join av30_factor_pisos.optimizacion_num_pisos np 
        on np.id_optimizacion = o.id
       and np.num_pisos = 5 
  join av30_factor_pisos.optimizacion_param op 
        on op.id_optimizacion_num_pisos = np.id
       and op.iteracion = 1
  join av30_factor_pisos.optimizacion_param_predio opp 
        on opp.id_proceso = op.id_proceso 
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = opp.rol 
 where o.id = 2
 order by 1
  into outfile 'E:/mysql-8.0.43-winx64/load/muestras_5_pisos.csv'
fields terminated by ';' 
 lines terminated by '\n';

-- 08/09/2025

-- procesos para consolidar muestras para analizar clases sin factor pisos
-- (y cuyo avaluo por lo tanto no dependen de la iteracion)
create table av30_factor_pisos.proceso as
select op.id_proceso as id,
       np.num_pisos 
  from av30_factor_pisos.optimizacion o
  join av30_factor_pisos.optimizacion_num_pisos np
        on np.id_optimizacion = o.id
  join av30_factor_pisos.optimizacion_param op 
        on op.id_optimizacion_num_pisos = np.id
       and op.iteracion = 1
 where o.id = 2
 union all
select id, 1
  from av30_proceso.proceso s
 where s.id = 35322;

create table av30_factor_pisos.avaluo_clase as 
select a.id_proceso,
       p.rol,
       p.tipo,
       p.piso_maximo,
       'C' as clase,
       a.avaluo
  from av30_factor_pisos.proceso s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = a.rol 
       and p.tipo in ('RI', 'PA')
 where and coalesce(p.piso_maximo, 1) between 1 and 2
   and exists (
select 1 
  from av30_catastro.linea l
 where l.id_catastro = 12 
   and l.rol = p.rol 
   and l.tipo_construccion = 1
   and l.cod_clase = 'C'
)
   and not exists (
select 1 
  from av30_catastro.linea l
 where l.id_catastro = 12 
   and l.rol = p.rol 
   and l.tipo_construccion = 1
   and l.cod_clase = 'B'
);

alter table av30_factor_pisos.avaluo_clase
 add primary key (rol);

insert into av30_factor_pisos.avaluo_clase(
       id_proceso,
       rol,
       tipo,
       piso_maximo,
       clase,
       avaluo
)
select a.id_proceso,
       p.rol,
       p.tipo,
       p.piso_maximo,
       'K' as clase,
       a.avaluo
  from av30_factor_pisos.proceso s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = a.rol 
       and p.tipo in ('RI', 'PA')
  left join av30_factor_pisos.avaluo_clase ac 
        on ac.rol = a.rol
 where coalesce(p.piso_maximo, 1) between 1 and 2
   and ac.rol is null
   and exists (
select 1 
  from av30_catastro.linea l
 where l.id_catastro = 12 
   and l.rol = p.rol 
   and l.tipo_construccion = 1
   and l.cod_clase = 'K'
)
   and not exists (
select 1 
  from av30_catastro.linea l
 where l.id_catastro = 12 
   and l.rol = p.rol 
   and l.tipo_construccion = 1
   and l.cod_clase = 'B'
);

-- lo anterior se repite para clases G y E

insert into av30_factor_pisos.avaluo_clase(
       id_proceso,
       rol,
       tipo,
       piso_maximo,
       clase,
       avaluo
)
select ac.id_proceso,
       p.rol_padre, 
       ac.clase,
       'RP' as tipo,
       max(ac.piso_maximo) as piso_maximo,
       sum(ac.avaluo) as avaluo
  from av30_factor_pisos.avaluo_clase ac
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = ac.rol 
 where ac.tipo = 'PA'
 group by 1, 2, 3;

-- 10/09/2025

-- revision avaluo construccion
select a.rol,
       a.tipo,
       a.num_linea,
       a.superficie,
       l.cod_clase,
       l.calidad,
       a.avaluo,
       lc.factor_comuna,
       lc.factor_condicion,
       lc.factor_depreciacion,
       lc.factor_pisos,
       a.valor_unitario,
       round(a.avaluo 
             / a.superficie
             / coalesce(lc.factor_comuna, 1)
             / coalesce(lc.factor_condicion, 1)
             / coalesce(lc.factor_depreciacion, 1)
             / coalesce(lc.factor_pisos, 1)
       ) vut_deducido,
       a.factor_actualizacion,
       vc.valor,
       round(pp.factor_construccion * vc.valor * a.factor_actualizacion) valor_actualizado
  from av30_proceso.proceso s 
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_simulacion.linea_construccion lc 
        on lc.id_proceso = s.id
       and lc.rol = l.rol
       and lc.num_linea = l.num_linea
  join av30_param_construccion.valor_construccion vc 
        on vc.id_param = s.id_param_valor_construccion
       and vc.cod_clase = l.cod_clase
       and vc.calidad = l.calidad
 where s.simulacion = 19
   and lc.factor_pisos is not null
 limit 20;

-- revision avaluo terreno
select a.rol,
       a.tipo,
       a.num_linea,
       a.superficie,
       a.avaluo,
       lt.factor_corrector_terreno,
       lt.factor_excepcion,
       lt.factor_guia_terreno,
       lt.factor_superficie,
       a.valor_unitario,
       round(a.avaluo 
             / a.superficie
             / coalesce(lt.factor_corrector_terreno, 1)
             / coalesce(lt.factor_guia_terreno, 1)
       ) vut_deducido,
       a.factor_actualizacion,
       v.valor,
       round(pp.factor_terreno * v.valor * a.factor_actualizacion) valor_actualizado
  from av30_proceso.proceso s 
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1 
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id 
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id
       and a.rol = p.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea
  join av30_param_terreno.valor_terreno v
        on v.id_param = s.id_param_valor_terreno
       and v.cod_comuna = p.cod_comuna
       and v.cod_ah = ls.cod_ah
 where s.simulacion = 19
 limit 20;

-- 24/09/2025

alter table av30_simulacion_ext.predio_terreno
    add rol_asociado varchar(15),
    add factor_pisos decimal(6,2);

-- 25/09/2025

insert into av30_catastro.catastro(
    fecha_catastro,
    fecha_creacion,
    eac,
    tipo,
    activo,
    nombre
) values (
    '2025-09-25',
    now(),
    '19',
    'catastro',
    0,
    'catastro no agricola marzo 2025, BC antes de correccion'
);

create table av30_catastro.dif_bc_sim0 as
select p.rol,
       s.simulacion,
       p.avaluo avaluo_vigente,
       a.avaluo,
       -- a.avaluo_terreno,
       -- a.avaluo_construccion,
       a.avaluo_bienes_comunes,
       b.avaluo av_bc,
       -- b.avaluo_terreno avt_bc,
       -- b.avaluo_construccion avc_bc,
       -- a.avaluo_global,
       bc.rol_bien_comun,
       bc.factor_prorrateo,
       bc0.factor_prorrateo factor_prorrateo_anterior,
       pbc.avaluo avaluo_bc_vigente,
       abc.avaluo avaluo_bc,
       round(abc.avaluo * bc.factor_prorrateo) avaluo_prorrateado_bc,
       round(abc.avaluo * bc0.factor_prorrateo) avaluo_prorrateado_bc_ant
  from (
select a0.rol
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.simulacion = 27
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id
       -- and a0.rol in ('053010631200099', '053020015900015') 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id
       and a1.rol = a0.rol 
 where s0.simulacion = 0
   and a1.avaluo <> a0.avaluo
) t
  join av30_proceso.proceso s
        on s.simulacion in (0, 27)
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.rol = t.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
       and a.rol = t.rol
  join av30_simulacion.predio_avaluo_bc b
        on b.id_proceso = s.id
       and b.rol = t.rol
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = s.id_catastro 
       and bc.rol_predio = p.rol 
  join av30_catastro.bien_comun bc0
        on bc0.id_catastro = 13
       and bc0.rol_predio = p.rol 
  join av30_simulacion.predio_avaluo abc
        on abc.id_proceso = s.id
       and abc.rol = bc.rol_bien_comun
  join av30_catastro.predio pbc
        on pbc.id_catastro = s.id_catastro
       and pbc.rol = bc.rol_bien_comun
 order by 1, 2;

alter table av30_catastro.dif_bc_sim0 add primary key(rol, simulacion);

alter table av30_catastro.dif_bc_sim0 add situacion varchar(100);

update av30_catastro.dif_bc_sim0
   set situacion = 'calculo ok con prorrateo anterior'
 where situacion is null
   and simulacion = 0
   and abs(avaluo_bienes_comunes - avaluo_prorrateado_bc_ant) <= 1;

ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY avaluo_vigente decimal(20) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY avaluo decimal(20) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY avaluo_bienes_comunes decimal(20) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY av_bc decimal(20) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY rol_bien_comun varchar(15) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY factor_prorrateo decimal(8,6) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY factor_prorrateo_anterior decimal(8,6) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY avaluo_bc_vigente decimal(20) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY avaluo_bc decimal(20) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY avaluo_prorrateado_bc decimal(23) NULL;
ALTER TABLE av30_catastro.dif_bc_sim0 MODIFY avaluo_prorrateado_bc_ant decimal(23) NULL;

insert into av30_catastro.dif_bc_sim0(rol, simulacion)
select a0.rol, 0
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.simulacion = 27
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id
       -- and a0.rol in ('053010631200099', '053020015900015') 
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id
       and a1.rol = a0.rol 
  left join av30_catastro.dif_bc_sim0 dbs 
        on dbs.rol = a0.rol
 where s0.simulacion = 0
   and a1.avaluo <> a0.avaluo
   and dbs.rol is null;

update av30_catastro.dif_bc_sim0 d
  join av30_proceso.proceso s0
        on s0.simulacion = 0
  join av30_proceso.proceso s1
        on s1.simulacion = 27
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = d.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id
       and a0.rol = d.rol
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id
       and a1.rol = d.rol
   set situacion = 'con la correccion BC aparece avaluo BC y se corrige avaluo total'
 where d.simulacion = 0
   and d.situacion is null
   and a0.avaluo_bienes_comunes is null
   and a1.avaluo_bienes_comunes is not null
   and abs(p.avaluo - a1.avaluo) <= 1;

update av30_catastro.dif_bc_sim0 d
  join av30_proceso.proceso s0
        on s0.simulacion = 0
  join av30_proceso.proceso s1
        on s1.simulacion = 27
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = d.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id
       and a0.rol = d.rol
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id
       and a1.rol = d.rol
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 12
       and bc.rol_predio = d.rol 
  join av30_catastro.bien_comun bca
        on bca.id_catastro = 13
       and bca.rol_predio = d.rol 
  join av30_catastro.predio pbc
        on pbc.id_catastro = 12
       and pbc.rol = bca.rol_bien_comun 
       and pbc.tipo = 'BC'
  left join av30_catastro.predio pbca
        on pbca.id_catastro = 12
       and pbca.rol = bc.rol_bien_comun 
   set situacion = 'asociacion a BC paso de BC 151050672790034 a 151050672990034, que no se encuentra'
 where d.simulacion = 0
   and d.situacion is null
   and bca.rol_bien_comun = '151050672790034'
   and bc.rol_bien_comun = '151050672990034'
   and pbca.rol is null;

select d.rol,
       p.avaluo,
       a0.avaluo,
       a1.avaluo,
       bca.rol_bien_comun,
       bca.factor_prorrateo,
       a0.avaluo_bienes_comunes,
       a1.avaluo_bienes_comunes 
  from av30_catastro.dif_bc_sim0 d
  join av30_proceso.proceso s0
        on s0.simulacion = 0
  join av30_proceso.proceso s1
        on s1.simulacion = 27
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = d.rol 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id
       and a0.rol = d.rol
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id
       and a1.rol = d.rol
  left join av30_catastro.bien_comun bc 
        on bc.id_catastro = 12
       and bc.rol_predio = d.rol 
  join av30_catastro.bien_comun bca
        on bca.id_catastro = 13
       and bca.rol_predio = d.rol 
  left join av30_catastro.predio pbc
        on pbc.id_catastro = 12
       and pbc.rol = bca.rol_bien_comun 
       and pbc.tipo = 'BC'
  left join av30_catastro.predio pbca
        on pbca.id_catastro = 12
       and pbca.rol = bc.rol_bien_comun 
 where d.simulacion = 0
   and d.situacion is null;

update av30_catastro.dif_bc_sim0 d
   set situacion = 'predio 151600130900012 estaba asociado a BC 151600130990012, con prorrateo 0.7 ($ 235M)'
 where d.simulacion = 0
   and d.situacion is null;

select situacion,
       count(*)       
  from av30_catastro.dif_bc_sim0
 where simulacion = 0
 group by 1
 order by count(*) desc;

select d.rol,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.avaluo,
       a01.avaluo,
       a0.avaluo,
       d.situacion
  from av30_catastro.dif_bc_sim0 d
  join av30_catastro.predio p 
        on p.id_catastro = 12 
       and p.rol = d.rol
  join av30_proceso.proceso s01 
        on s01.simulacion = 0.1
  join av30_proceso.proceso s0
        on s0.simulacion = 0
  join av30_simulacion.predio_avaluo a01
        on a01.id_proceso = s01.id 
       and a01.rol = d.rol
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id 
       and a0.rol = d.rol
 where d.simulacion = 0
 order by d.rol
  into outfile 'E:/mysql-8.0.43-winx64/load/diferencias_bc.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 30/09/2025

insert into av30_simulacion.cp_conjunto_predios(
    descripcion,
    id_catastro
) values (
    'muestras para coef altura construccion, base simulacion',
    12
);

insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select 90, rol
  from av30_simulacion.cp_predio
 where id_conjunto_predios = 88;

-- 08/10/2025

create table av30_stage.bien_comun_2 (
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

alter table av30_stage.bien_comun_2 add index idx_stgbcm2_eac(eac);
alter table av30_stage.bien_comun_2 add index idx_stgbcm2_rol(rol, eac);
alter table av30_stage.bien_comun_2 add index idx_stgbcm2_rbc(rol, rol_bc);
alter table av30_stage.bien_comun_2 add index idx_stgbcm2_rbc2(eac, rol, rol_bc);
 
load data infile '/Users/Shared/BR_PARTIC_BCS.TXT'
into table av30_stage.bien_comun_2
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
  join av30_stage.bien_comun_2 bc2
        on bc2.eac = b.eac_base
       and bc2.rol_bc = bc.rol_bien_comun
       and bc2.rol = bc.rol_predio
       and bc2.factor_prorrateo <> bc.factor_prorrateo
   set bc.factor_prorrateo_bak = bc.factor_prorrateo,
       bc.factor_prorrateo = bc2.factor_prorrateo
 where bc.id_catastro = 13;

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion,
    tipo_moneda_montos,
    moneda_montos
) values (
    'valor_terreno',
    now(),
    '19',
    1,
    'valores 08/oct/2025',
    '$',
    20252
); 

-- 09/10/2025

update av30_catastro_ext.bien_comun bc
  join av30_catastro_ext.piso_maximo_omision pmo
        on pmo.id_catastro = bc.id_catastro
       and pmo.rol = bc.rol
   set bc.clase = 'E'
 where bc.id_catastro = 13;

update av30_catastro_ext.piso_maximo pm
  join av30_catastro_ext.piso_maximo_omision o
        on o.id_catastro = pm.id_catastro
       and o.rol = pm.rol
  join av30_catastro.predio p
        on p.id_catastro = pm.id_catastro
       and p.rol = pm.rol 
   set pm.piso_maximo_propio = p.piso_maximo    
 where pm.id_catastro = 13;

update av30_catastro_ext.piso_maximo u
  join (select p.rol, 
               max(pm.piso_maximo) piso_maximo
          from av30_catastro.predio p 
          join av30_catastro.bien_comun bc 
            on bc.id_catastro = p.id_catastro 
           and bc.rol_predio = p.rol 
          join av30_catastro.predio b 
                on b.id_catastro = p.id_catastro
               and b.rol = bc.rol_bien_comun 
               and b.tipo = 'BC'
          join av30_catastro_ext.bien_comun ebc
                on ebc.id_catastro = p.id_catastro 
               and ebc.rol = b.rol
               and ebc.clase = 'E' -- edificio
          join av30_catastro_ext.piso_maximo pm
                on pm.id_catastro = p.id_catastro 
               and pm.rol = b.rol 
         where p.id_catastro = 13
           and p.tiene_bien_comun = 1
         group by 1
        ) m on m.rol = u.rol
   set u.piso_maximo_bc = m.piso_maximo
 where u.id_catastro = 13
   and u.piso_maximo_bc is null; 

insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values (20221, 20252, 1.248795);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values (20222, 20252, 1.166008);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values (20231, 20252, 1.107321);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values (20232, 20252, 1.084545);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values (20241, 20252, 1.065369);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values (20242, 20252, 1.040399);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values (20251, 20252, 1.019);

alter table av30_catastro_ext.predio_terreno
   add rol_superficie_maxima varchar(15),
   add num_linea_superficie_maxima int,
   add superficie decimal(11,2);

-- 13/10/2025

select c.cod_direccion_regional,
       c.codigo,
       c.nombre,
       p.manzana,
       p.num_predio,
       p.rol,
       case p.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           else 'otro'
       end tipo,
       coalesce(p.tiene_bien_comun, 0) tiene_bien_comun,
       case when p.tiene_bien_comun = 1 then coalesce(pt.rol_superficie_maxima, '') else '' end rol_bc,
       ls.cod_ah,
       p.cod_destino,
       coalesce(pm.piso_maximo, '') piso_maximo,
       round(p.avaluo * 1.22551) avaluo_vigente,
       a.avaluo avaluo_simulacion,
       round(a.avaluo / 38362.1, 4) avaluo_simulacion_uf,
       m.valor avaluo_muestra,
       round(round(a.avaluo / 38362.1, 4) / m.valor , 2) avaluo_sim_vs_muestra
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       -- and p.rol in ('054060000100009', '054060000200003')
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_muestras.muestra m 
        on m.rol = p.rol
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = s.id_catastro 
       and pm.rol = p.rol
  left join av30_catastro_ext.predio_terreno pt 
        on pt.id_catastro = s.id_catastro 
       and pt.rol = p.rol 
  left join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = pt.rol_superficie_maxima 
       and ls.tipo_terreno = 1
       and ls.num_linea = pt.num_linea_superficie_maxima 
 where s.eac = '19'
   and s.simulacion = 33
   and p.avaluo is not null
   and a.avaluo is not null
   and m.valor > 0
 limit 100;
/* order by 1, 2, 3, 4
  into outfile 'E:/mysql-8.0.43-winx64/load/sim33.csv' 
fields terminated by ';' 
lines terminated by '\n';
*/

select c.cod_direccion_regional,
       c.codigo cod_comuna,
       c.nombre comuna,
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio predio_cnp,
       l.num_linea,
       round(l.avaluo * 1.248795) avaluo_vigente,
       a.avaluo avaluo_simulacion,
       (a.avaluo / round(l.avaluo * 1.248795) - 1) * 100 porcentaje_variacion,
       l.superficie,
       p.piso_maximo,
       l.cod_clase,
       l.calidad,
       round(v.valor) valor_unitario,
       l.ano_construccion,
       l.factor_depreciacion,
       lc.factor_depreciacion,
       l.cod_condicion,
       cc.factor coef_condicion,
       l.factor_otros
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1 
       and l.cod_condicion = 'CI'
  join av30_general.condicion_construccion cc
        on cc.codigo = l.cod_condicion
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo
       and lc.rol = p.rol
       and lc.num_linea = l.num_linea
  join av30_param_construccion.valor_construccion v
        on v.id_param = s.id_param_valor_construccion
       and v.cod_clase = l.cod_clase
       and v.calidad = l.calidad
 where s.simulacion = 23
 order by 1, 2, 3, 4, 5, 6, 7
  into outfile '/Users/Shared/lineas_condicion_CI.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 22/10/2025

-- id 338
insert into av30_simulacion.cp_conjunto_predios(
       id_catastro,
       descripcion
) values (
       13,
       'diferencias en factor altura'
);

insert into av30_simulacion.cp_predio(
       id_conjunto_predios,
       rol
)
select distinct
       338,
       rol
  from av30_catastro_ext.dif_factor_altura
 where id_catastro = 13;

-- verificacion de coincidencias excluyendo factores comerciales
-- (2 diferencias sobre $ 1)
select abs(a.avaluo - l.avaluo),
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_simulacion.linea_construccion c
        on c.id_proceso = s.id_avaluo
       and c.rol = l.rol
       and c.num_linea = l.num_linea
       and coalesce(c.factor_corrector_comercial, 1) = coalesce(l.factor_corrector_comercial, 1)
       and coalesce(c.factor_guia_comercial, 1) = coalesce(l.factor_guia_comercial, 1)
 where s.eac = '19'
   and s.simulacion = 25
 group by 1
 order by 1 desc;

insert into av30_simulacion.exenciones_y_tasas(
       id_proceso,
       exencion_habitacional_vigente,
       monto_cambio_tasa_vigente,
       tasa_habitacional_tramo1,
       tasa_habitacional_tramo2,
       tasa_no_habitacional
) 
select s.id,
       avaluo30.get_monto_exencion_habitacional(e.eac_base),
       avaluo30.get_monto_cambio_tasa(e.eac_base),
       avaluo30.get_tasa_habitacional_tramo1(e.eac_base),
       avaluo30.get_tasa_habitacional_tramo2(e.eac_base),
       avaluo30.get_tasa_no_habitacional(e.eac_base)
  from av30_proceso.proceso s
  join av30_proceso.eac e
        on e.eac = s.eac
 where s.id in (27257, 27528);

            update av30_simulacion.exenciones_y_tasas
               set exencion_habitacional = exencion_habitacional_vigente,
                   monto_cambio_tasa = monto_cambio_tasa_vigente
             where id_proceso in (27527, 27528);

-- verificacion de avaluo exento
select abs(coalesce(round(e.avaluo_exento * coalesce(ipc.factor_actualizacion, 1)), 0) 
                    - round(p.avaluo_exento_dw * coalesce(ipc_dw.factor_actualizacion, 1))) dif_avaluo,
       /* p.rol,
       p.avaluo,
       p.avaluo_exento_dw,
       p.moneda_avaluo_exento_dw,
       e.avaluo_exento,
       round(p.avaluo_exento_dw * coalesce(ipc_dw.factor_actualizacion, 1)) avaluo_exento_vig,
       round(e.avaluo_exento * coalesce(ipc.factor_actualizacion, 1)) avaluo_exento_sim,
       */
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol 
  left join av30_general.cambio_moneda ipc
        on ipc.moneda1 = 20221
       and ipc.moneda2 = 20252 
  left join av30_general.cambio_moneda ipc_dw
        on ipc_dw.moneda1 = coalesce(p.moneda_avaluo_exento_dw, 20221)
       and ipc_dw.moneda2 = 20252 
 where s.eac = '19'
   and s.simulacion = 27
   and abs(a.avaluo - p.avaluo) <= 100
   -- and e.avaluo_exento > 0
   -- and p.moneda_avaluo_exento_dw is null
   -- and a.avaluo > e.avaluo_exento
   -- and p.avaluo > 50000000
   -- and p.avaluo_exento_dw > 0
 group by 1
 order by 1
 -- limit 20
 ;

-- 15/10/2025:

select c.cod_direccion_regional,
       c.codigo,
       c.nombre,
       p.manzana,
       p.num_predio,
       p.rol,
       case p.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           else 'otro'
       end tipo,
       coalesce(p.tiene_bien_comun, 0) tiene_bien_comun,
       case when p.tiene_bien_comun = 1 then coalesce(pt.rol_superficie_maxima, '') else '' end rol_bc,
       ls.cod_ah,
       p.cod_destino,
       coalesce(pm.piso_maximo, '') piso_maximo,
       round(p.avaluo * 1.248795) avaluo_vigente,
       a.avaluo avaluo_simulacion,
       round(a.avaluo / 39133.45, 4) avaluo_simulacion_uf,
       m.valor avaluo_muestra,
       round(round(a.avaluo / 39133.45, 4) / m.valor , 2) avaluo_sim_vs_muestra
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_muestras.muestra m 
        on m.rol = p.rol
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = s.id_catastro 
       and pm.rol = p.rol
  left join av30_catastro_ext.predio_terreno pt 
        on pt.id_catastro = s.id_catastro 
       and pt.rol = p.rol 
  left join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = pt.rol_superficie_maxima 
       and ls.tipo_terreno = 1
       and ls.num_linea = pt.num_linea_superficie_maxima 
 where s.eac = '19'
   and s.simulacion = 1030
   and p.avaluo is not null
   and a.avaluo is not null
   and m.valor > 0
 order by 1, 2, 3, 4
  into outfile 'E:/mysql-8.0.43-winx64/load/sim1030.csv' 
fields terminated by ';' 
lines terminated by '\n';

-- 17/10/2025:

insert into av30_simulacion.cp_conjunto_predios(
    id_catastro,
    descripcion 
) values (
    14,
    'muestras para CCA con valor terreno, todos los BC'
);

-- 20/10/2025:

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

-- 21/10/2025

-- crea conjunto -> 94
insert into av30_simulacion.cp_conjunto_predios(
    id_catastro,
    descripcion
) values (
    12,
    'predios con cambio en factor de altura (debido a corrección en piso máximo)'
);

insert into av30_simulacion.cp_predio(
       id_conjunto_predios,
       rol 
)
select distinct 
       94,
       rol 
  from av30_catastro_ext.dif_factor_altura 
 where id_catastro = 12;

-- completa conjunto, no agrego nada
call avaluo30.completa_conjunto_predios(94);

-- 22/10/2025

-- id 338
insert into av30_simulacion.cp_conjunto_predios(
       id_catastro,
       descripcion
) values (
       13,
       'diferencias en factor altura'
);

insert into av30_simulacion.cp_predio(
       id_conjunto_predios,
       rol
)
select distinct
       338,
       rol
  from av30_catastro_ext.dif_factor_altura
 where id_catastro = 13;

-- verificacion de coincidencias excluyendo factores comerciales
-- (2 diferencias sobre $ 1)
select abs(a.avaluo - l.avaluo),
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_construccion = 1 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  join av30_simulacion.linea_construccion c
        on c.id_proceso = s.id_avaluo
       and c.rol = l.rol
       and c.num_linea = l.num_linea
       and coalesce(c.factor_corrector_comercial, 1) = coalesce(l.factor_corrector_comercial, 1)
       and coalesce(c.factor_guia_comercial, 1) = coalesce(l.factor_guia_comercial, 1)
 where s.eac = '19'
   and s.simulacion = 25
 group by 1
 order by 1 desc;

insert into av30_simulacion.exenciones_y_tasas(
       id_proceso,
       exencion_habitacional_vigente,
       monto_cambio_tasa_vigente,
       tasa_habitacional_tramo1,
       tasa_habitacional_tramo2,
       tasa_no_habitacional
) 
select s.id,
       avaluo30.get_monto_exencion_habitacional(e.eac_base),
       avaluo30.get_monto_cambio_tasa(e.eac_base),
       avaluo30.get_tasa_habitacional_tramo1(e.eac_base),
       avaluo30.get_tasa_habitacional_tramo2(e.eac_base),
       avaluo30.get_tasa_no_habitacional(e.eac_base)
  from av30_proceso.proceso s
  join av30_proceso.eac e
        on e.eac = s.eac
 where s.id in (27257, 27528);

            update av30_simulacion.exenciones_y_tasas
               set exencion_habitacional = exencion_habitacional_vigente,
                   monto_cambio_tasa = monto_cambio_tasa_vigente
             where id_proceso in (27527, 27528);

-- verificacion de avaluo exento
select abs(coalesce(round(e.avaluo_exento * coalesce(ipc.factor_actualizacion, 1)), 0) 
                    - round(p.avaluo_exento_dw * coalesce(ipc_dw.factor_actualizacion, 1))) dif_avaluo,
       /* p.rol,
       p.avaluo,
       p.avaluo_exento_dw,
       p.moneda_avaluo_exento_dw,
       e.avaluo_exento,
       round(p.avaluo_exento_dw * coalesce(ipc_dw.factor_actualizacion, 1)) avaluo_exento_vig,
       round(e.avaluo_exento * coalesce(ipc.factor_actualizacion, 1)) avaluo_exento_sim,
       */
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol 
  left join av30_general.cambio_moneda ipc
        on ipc.moneda1 = 20221
       and ipc.moneda2 = 20252 
  left join av30_general.cambio_moneda ipc_dw
        on ipc_dw.moneda1 = coalesce(p.moneda_avaluo_exento_dw, 20221)
       and ipc_dw.moneda2 = 20252 
 where s.eac = '19'
   and s.simulacion = 27
   and abs(a.avaluo - p.avaluo) <= 100
   -- and e.avaluo_exento > 0
   -- and p.moneda_avaluo_exento_dw is null
   -- and a.avaluo > e.avaluo_exento
   -- and p.avaluo > 50000000
   -- and p.avaluo_exento_dw > 0
 group by 1
 order by 1
 -- limit 20
 ;
