-- 30/10/2025
alter table av30_proceso.param_proceso add version_factor_superficie decimal(1,0);

insert into av30_simulacion.cp_conjunto_predios(id_catastro, descripcion) 
values(14, 'predios con cambio en factor de altura');

load data infile 'E:/mysql-8.0.43-winx64/load/predios_impacto_pm.csv'
into table av30_simulacion.cp_predio
character set latin1
fields terminated by ';'
lines terminated by '\n'
(rol)
set id_conjunto_predios = 95;

insert into av30_simulacion.cp_conjunto_predios(id_catastro, descripcion) 
values(14, 'predios con cambio en factor de altura (union)');

insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select distinct 96, rol
  from av30_simulacion.cp_predio
 where id_conjunto_predios in (94, 95);

-- diferencias en avaluo excluyendo conjunto 96
select count(*),
       sum(case when p.avaluo = a.avaluo then 1 else 0 end) count_iguales,
       sum(case when abs(p.avaluo - a.avaluo) <= 10 then 1 else 0 end) count_dif_10,
       sum(case when abs(p.avaluo - a.avaluo) <= 100 then 1 else 0 end) count_dif_100,
       sum(case when abs(p.avaluo - a.avaluo) <= 1000 then 1 else 0 end) count_dif_1000,
       sum(case when abs(p.avaluo - a.avaluo) <= 10000 then 1 else 0 end) count_dif_10000,
       sum(case when abs(p.avaluo - a.avaluo) <= 100000 then 1 else 0 end) count_dif_100000,
       sum(case when abs(p.avaluo - a.avaluo) <= 1000000 then 1 else 0 end) count_dif_1000000
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
 where s.eac = '19'
   and s.simulacion = 101
   and cp.rol is null;

-- diferencias en avaluo en conjunto 96 ($ 4.1 M promedio)
select count(*),
       sum(p.avaluo),
       sum(a.avaluo),
       sum(a.avaluo) - sum(p.avaluo),
       sum(abs(a.avaluo - p.avaluo))
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP') 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
 where s.eac = '19'
   and s.simulacion = 101;

-- reproduccion de giro
select p.rol,
       c.neta,
       c.adicional,
       c.total,
       round(1.22551 * cs.neta) sim_neta,
       round(1.22551 * cs.adicional) sim_adicional,
       round(1.22551 * cs.total) sim_total
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol 
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
 where s.eac = '19'
   and s.simulacion = 101
 limit 100;

-- diferencia de giro en conjunto 96
select p.rol,
       c.neta,
       c.adicional,
       c.total,
       round(1.22551 * cs.neta) sim_neta,
       round(1.22551 * cs.adicional) sim_adicional,
       round(1.22551 * cs.total) sim_total
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol 
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
 where s.eac = '19'
   and s.simulacion = 101
   and (c.neta > 0 or cs.neta > 0)
 order by abs(round(1.22551 * cs.neta) - c.neta) desc;

-- sum dif en giro, conjunto 96
select sum(round(1.22551 * coalesce(cs.neta, 0)) - c.neta) dif_neta,
       sum(round(1.22551 * coalesce(cs.adicional, 0)) - c.adicional) dif_adicional,
       sum(round(1.22551 * coalesce(cs.total, 0)) - c.total) dif_total,
       sum(abs(round(1.22551 * coalesce(cs.neta, 0)) - c.neta)) dif_abs_neta,
       sum(abs(round(1.22551 * coalesce(cs.adicional, 0)) - c.adicional)) dif_abs_adicional,
       sum(abs(round(1.22551 * coalesce(cs.total, 0)) - c.total)) dif_abs_total
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol 
       and c.num_cuota = 1 
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
 where s.eac = '19'
   and s.simulacion = 101;

-- cuota comparacion v/s cuota sin alza gradual
select p.rol,
       c.cuota_sin_alza_gradual,
       round(1.22551 * coalesce(cs.cuota_semestral, 0))
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_catastro.catastro_cuota_sag cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.cuota_sag c 
        on c.id_catastro_cuota_sag = cc.id
       and c.rol = p.rol 
  left join av30_simulacion.cuota_sag cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
 where s.eac = '19'
   and s.simulacion = 101
 limit 100;

-- sum diferencia entre cuota comparacion v/s cuota sin alza gradual
select count(*),
       sum(round(1.22551 * cs.cuota_semestral) - c.cuota_sin_alza_gradual),
       sum(abs(round(1.22551 * cs.cuota_semestral) - c.cuota_sin_alza_gradual))
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = 96
       and cp.rol = p.rol
  join av30_catastro.catastro_cuota_sag cc
        on cc.id_catastro = s.id_catastro
  left join av30_catastro.cuota_sag c 
        on c.id_catastro_cuota_sag = cc.id
       and c.rol = p.rol 
  left join av30_simulacion.cuota_sag cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
 where s.eac = '19'
   and s.simulacion = 101;

-- 04/11/2025

create table avaluo30.dif_avaluo as
select s.id as id_proceso,
       p.rol,
       c.nombre as comuna,
       p.cod_comuna,
       p.tipo,
       p.tiene_bien_comun,
       p.avaluo av_cat,
       a.avaluo av_sim,
       p.avaluo_terreno av_ter_cat,
       a.avaluo_terreno av_ter_sim,
       p.avaluo_construccion av_const_cat,
       a.avaluo_construccion av_const_sim,
       p.avaluo_global av_glb_cat,
       a.avaluo_global av_glb_sim,
       a.avaluo_bienes_comunes av_bc_sim
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
 where s.eac = '19'
   and s.simulacion in (100, 1063)
   and abs(p.avaluo - a.avaluo) > 10000;

alter table avaluo30.dif_avaluo add primary key (id_proceso, rol);

alter table avaluo30.dif_avaluo add causa_dif varchar(100) after rol;

select d.rol,
       d.comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       case d.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           when 'BC' then 'bien comun'
           when 'PA' then 'hijo'
           else '***'
       end as tipo,
       coalesce(d.tiene_bien_comun, 0) as tiene_bc,
       d.av_cat,
       d.av_sim,
       d.av_sim - d.av_cat as dif_avaluo,
       d.av_ter_cat,
       d.av_ter_sim,
       d.av_const_cat,
       d.av_const_sim,
       d.av_glb_cat,
       d.av_glb_sim,
       coalesce(d.av_bc_sim, 0) as av_bc_sim
  from avaluo30.dif_avaluo d
  join av30_catastro.predio p
        on p.id_catastro = 14
       and p.rol = d.rol 
 where d.id_proceso = 35410
 order by abs(d.av_sim - d.av_cat) desc
 limit 100
  into outfile 'E:/mysql-8.0.43-winx64/load/dif_avaluo.csv' 
fields terminated by ';' 
 lines terminated by '\n';

create table avaluo30.dif_avaluo_fa as
select p.rol,
       c.nombre as comuna,
       p.cod_comuna,
       p.tipo,
       p.tiene_bien_comun,
       a0.avaluo av_sim0,
       a1.avaluo av_sim1,
       a0.avaluo_terreno av_ter_sim0,
       a1.avaluo_terreno av_ter_sim1,
       a0.avaluo_construccion av_const_sim0,
       a1.avaluo_construccion av_const_sim1,
       a0.avaluo_global av_glb_sim0,
       a1.avaluo_global av_glb_sim1,
       a0.avaluo_bienes_comunes av_bc_sim0,
       a1.avaluo_bienes_comunes av_bc_sim1
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.eac = '19'
       and s1.simulacion = 1065
  join av30_catastro.predio p
        on p.id_catastro = s0.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = p.rol
  join av30_simulacion.predio_avaluo a1
        on a1.id_proceso = s1.id_avaluo 
       and a1.rol = p.rol
 where s0.eac = '19'
   and s0.simulacion = 1063
   and a0.avaluo <> a1.avaluo;

alter table avaluo30.dif_avaluo_fa add primary key (rol);

alter table avaluo30.dif_avaluo_fa add tiene_dif_fa decimal(1);
alter table avaluo30.dif_avaluo_fa add tiene_bc_dif_fa decimal(1);
alter table avaluo30.dif_avaluo_fa add tiene_hijo_dif_fa decimal(1);
alter table avaluo30.dif_avaluo_fa add tiene_dif_piso_max decimal(1);
alter table avaluo30.dif_avaluo_fa add eliminado decimal(1);
alter table avaluo30.dif_avaluo_fa add dif_pronosticada decimal(1);

update avaluo30.dif_avaluo_fa d
   set tiene_dif_fa = 1
 where exists (
select 1
  from av30_catastro.predio p
  join av30_proceso.proceso s0
        on s0.eac = '19'
       and s0.simulacion = 1063
  join av30_proceso.proceso s1
        on s1.eac = '19'
       and s1.simulacion = 1065
  join av30_simulacion.linea_terreno t0
        on t0.id_proceso = s0.id 
       and t0.rol = p.rol
  join av30_simulacion.linea_terreno t1
        on t1.id_proceso = s1.id 
       and t1.rol = p.rol
       and t1.num_linea = t0.num_linea 
       and coalesce(t0.factor_altura, 1) <> coalesce(t1.factor_altura, 1)
 where p.id_catastro = 14
   and p.rol = d.rol);  

update avaluo30.dif_avaluo_fa d
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 14
       and bc.rol_predio = d.rol
  join avaluo30.dif_avaluo_fa db
        on db.rol = bc.rol_bien_comun 
   set d.tiene_bc_dif_fa = 1
 where d.tiene_bien_comun = 1;

update avaluo30.dif_avaluo_fa d
  join av30_catastro.predio h
        on h.id_catastro = 14
       and h.rol_padre = d.rol
  join avaluo30.dif_avaluo_fa dh
        on dh.rol = h.rol
   set d.tiene_hijo_dif_fa = 1
 where d.tipo = 'RP';

update avaluo30.dif_avaluo_fa d
  join av30_catastro.predio p
        on p.id_catastro = 14
       and p.rol = d.rol
  join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = p.id_catastro 
       and pm.rol = d.rol
       and coalesce(p.piso_maximo, -100) <> coalesce(pm.piso_maximo, -100)
   set d.tiene_dif_piso_max = 1;

select tiene_dif_fa,
       tipo,
       tiene_bien_comun,
       tiene_bc_dif_fa,
       tiene_hijo_dif_fa,
       tiene_dif_piso_max,
       count(*)
  from avaluo30.dif_avaluo_fa
 group by 1, 2, 3, 4, 5, 6
 order by 1, 2, 3, 4, 5, 6;

-- revisar estos casos
select tiene_dif_fa,
       tipo,
       tiene_bien_comun,
       tiene_bc_dif_fa,
       tiene_hijo_dif_fa,
       tiene_dif_piso_max,
       count(*)
  from avaluo30.dif_avaluo_fa
 where tiene_dif_fa = 1
   and tiene_dif_piso_max is null 
 group by 1, 2, 3, 4, 5, 6
 order by 1, 2, 3, 4, 5, 6;

-- lineas de terreno con diferencia en avaluo (siempre a causa de diferencia en factor de altura)
-- (no hay diferencia en avaluo de construccion)
select count(*)
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.eac = '19'
       and s1.simulacion = 1065
  join av30_catastro.predio p
        on p.id_catastro = s0.id_catastro 
  join av30_catastro.linea l 
        on l.id_catastro = s0.id_catastro 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = p.rol 
       and a0.tipo = l.tipo 
       and a0.num_linea = l.num_linea 
  join av30_simulacion.linea_avaluo a1
        on a1.id_proceso = s1.id_avaluo 
       and a1.rol = p.rol 
       and a1.tipo = l.tipo 
       and a1.num_linea = l.num_linea       
       and a1.avaluo <> a0.avaluo
  join av30_simulacion.linea_terreno t0 
        on t0.id_proceso = s0.id_avaluo 
       and t0.rol = p.rol 
       and t0.num_linea = l.num_linea 
  join av30_simulacion.linea_terreno t1
        on t1.id_proceso = s1.id_avaluo 
       and t1.rol = p.rol 
       and t1.num_linea = l.num_linea 
       and coalesce(t1.factor_altura, -100) <> coalesce(t0.factor_altura, -100)
 where s0.eac = '19'
   and s0.simulacion = 1063;

-- 05/11/2025

-- eliminamos BCs que cambiaron de FA pero no tienen diferencia en piso maximo
update avaluo30.dif_avaluo_fa 
   set eliminado = 1
 where tipo = 'BC'
   and tiene_dif_piso_max is null;

-- eliminamos unidades asociadas a BCs eliminados
update avaluo30.dif_avaluo_fa d
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 14
       and bc.rol_predio = d.rol
  join avaluo30.dif_avaluo_fa b
        on b.rol = bc.rol_bien_comun  
       and b.eliminado = 1
   set d.eliminado = 1
 where d.tiene_bien_comun = 1;

-- verificamos que las 615 unidades eliminadas no tienen otros BCs que puedan haber cambiado
select count(*)
  from avaluo30.dif_avaluo_fa d
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 14
       and bc.rol_predio = d.rol 
 where d.eliminado = 1
   and d.tiene_bien_comun = 1;

create table avaluo30.dif_lineas_fa as
select p.rol,
       case p.tipo
           when 'BC' then 'bien comun'
           when 'RI' then 'individual'
           else '*'
       end tipo,
       p.piso_maximo piso_maximo_catastro,
       pm.piso_maximo piso_maximo_calc,
       l.num_linea,
       l.cod_ah,
       l.factor_altura factor_altura_catastro,
       -- t0.factor_altura,
       t1.factor_altura factor_altura_sim,
       fa.piso_desde,
       fa.piso_hasta,
       fa.factor factor_altura
  from avaluo30.dif_avaluo_fa d
  join av30_proceso.proceso s0
        on s0.eac = '19'
       and s0.simulacion = 1063 
  join av30_proceso.proceso s1
        on s1.eac = '19'
       and s1.simulacion = 1065
  join av30_catastro.predio p
        on p.id_catastro = s0.id_catastro 
       and p.rol = d.rol 
  join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = s0.id_catastro 
       and pm.rol = d.rol 
  join av30_catastro.linea l
        on l.id_catastro = s0.id_catastro 
       and l.rol = d.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_terreno t0
        on t0.id_proceso = s0.id_avaluo  
       and t0.rol = d.rol 
       and t0.num_linea = l.num_linea 
  join av30_simulacion.linea_terreno t1
        on t1.id_proceso = s1.id_avaluo  
       and t1.rol = d.rol 
       and t1.num_linea = l.num_linea 
  left join av30_param_terreno.factor_altura fa
        on fa.id_param = 19
       and fa.cod_comuna = p.cod_comuna 
       and fa.cod_ah = l.cod_ah
       and fa.piso_desde <= coalesce(p.piso_maximo, 0) 
       and (fa.piso_hasta is null or coalesce(p.piso_maximo, 0) <= fa.piso_hasta)
 where d.eliminado is null
   -- and t0.factor_altura <> 1
   -- and t1.factor_altura is null
 order by p.rol,
       l.num_linea,
       fa.piso_desde;

alter table avaluo30.dif_lineas_fa add situacion varchar(500);

update avaluo30.dif_lineas_fa d 
   set situacion = 'sin lineas de construccion en piso <= 75, condicion <> (''SB'', ''SC'')'
 where d.piso_maximo_calc is null
   and not exists (
select 1
  from av30_catastro.linea l
 where l.id_catastro = 14
   and l.rol = d.rol
   and l.tipo_construccion = 1
   and coalesce(l.cod_condicion, '_') not in ('SB', 'SC')
   and l.numero_piso <= 75);

update avaluo30.dif_lineas_fa dl
  join avaluo30.dif_avaluo_fa dp
        on dp.rol = dl.rol
       and dp.tiene_bien_comun is null
   set situacion = concat(situacion, ', no tiene BC')
 where dl.piso_maximo_calc is null
   and dl.tipo = 'individual';

update avaluo30.dif_lineas_fa dl
  join avaluo30.dif_avaluo_fa dp
        on dp.rol = dl.rol
       and dp.tiene_bien_comun is not null
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 14
       and bc.rol_predio = dp.rol
  left join avaluo30.dif_avaluo_fa db
        on db.rol = bc.rol_bien_comun 
   set situacion = concat(situacion, ', asociado a BC que mantiene avaluo')
 where dl.piso_maximo_calc is null
   and dl.tipo = 'individual'
   and db.rol is null;

/*
select tipo,
       situacion,
       case when piso_maximo_calc is null then 0 else 1 end tiene_piso_maximo_calc,
       case when factor_altura_sim is null then 0 else 1 end tiene_factor_altura_sim,
       count(*)
  from avaluo30.dif_lineas_fa
 group by 1, 2, 3, 4
 order by 1, 2, 3, 4;
*/

select situacion,
       tipo,
       case when piso_maximo_calc is null then 0 else 1 end tiene_piso_maximo_calc,
       case when factor_altura_sim is null then 0 else 1 end tiene_factor_altura_sim,
       count(*)
  from avaluo30.dif_lineas_fa
 group by 1, 2, 3, 4
 order by 5 desc, 1, 2, 3, 4;

update avaluo30.dif_lineas_fa d
   set d.situacion = concat(case when d.situacion is null then '' else concat(d.situacion, ', ') end, 'piso_maximo_calc < piso_desde')
 where d.piso_maximo_calc is not null
   and d.factor_altura_sim is null
   and d.piso_maximo_calc < d.piso_desde;

update avaluo30.dif_lineas_fa d
   set d.situacion = concat(case when d.situacion is null then '' else concat(d.situacion, ', ') end, 'piso_maximo_catastro es null y calculado es no null')
 where d.piso_maximo_calc is not null
   and d.piso_maximo_catastro is null;

update avaluo30.dif_avaluo_fa p
  join avaluo30.dif_lineas_fa l on l.rol = p.rol
   set p.situacion = l.situacion
 where p.tiene_bien_comun is null;

update avaluo30.dif_avaluo_fa
   set situacion = 'factor altura mal asignado en catastro'
 where tiene_bien_comun is null
   and situacion is null;

update avaluo30.dif_avaluo_fa p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 14
       and bc.rol_predio = p.rol
  join avaluo30.dif_lineas_fa l 
        on l.rol = bc.rol_bien_comun 
   set p.situacion = l.situacion
 where p.tiene_bien_comun = 1
   and p.situacion is null;

update avaluo30.dif_avaluo_fa p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 14
       and bc.rol_predio = p.rol
  join avaluo30.dif_avaluo_fa b 
        on b.rol = bc.rol_bien_comun 
   set p.situacion = b.situacion
 where p.tiene_bien_comun = 1
   and p.situacion is null;

-- 06/11/2025:

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion,
    moneda_montos
) values (
    'tasa',
    now(),
    '19',
    0,
    'tasas de la ley',
    20252
);

insert into av30_param_giro.tasas(
       id_param,
       cod_destino,
       avaluo_desde,
       avaluo_hasta,
       tasa
)
select 27864,
       cod_destino,
       avaluo_desde,
       avaluo_hasta,
       tasa
  from av30_param_giro.tasas
 where id_param = 350;

update av30_param_giro.tasas set tasa = 1.4 where id_param = 27864 and tasa = 1.042;
update av30_param_giro.tasas set tasa = 1.2 where id_param = 27864 and tasa = 0.893;

update av30_param_giro.tasas set avaluo_desde = 60158416 where id_param = 27864 and avaluo_desde = 47360490;
update av30_param_giro.tasas set avaluo_hasta = 60158416 where id_param = 27864 and avaluo_hasta = 47360490;
update av30_param_giro.tasas set avaluo_desde = 214851456 where id_param = 27864 and avaluo_desde = 169144585;
update av30_param_giro.tasas set avaluo_hasta = 214851456 where id_param = 27864 and avaluo_hasta = 169144585;

update av30_proceso.proceso s
   set id_param_tasa = 27864
 where id = 27534;

alter table av30_proceso.param_proceso add exponente_calculo_coef_superficie decimal(15,10);

-- 09/11/2025

alter table av30_proceso.proceso add usa_ml_construccion decimal(1);
 
alter table av30_proceso.proceso add id_param_coef_construccion_ml mediumint;

-- 10/11/2025

insert into av30_general.uf (semestre, fecha, valor)
values (20251, '2025-02-09', 38362.1);

insert into av30_general.uf (semestre, fecha, valor)
values (20252, '2025-08-09', 39133.45);

insert into av30_catastro_ext.unidades_bc (
       id_catastro,
       rol,
       tipo,
       num_unidades
)
select p.id_catastro,
       p.rol,
       p.tipo,
       count(*)
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_bien_comun = p.rol
  join av30_catastro.predio u 
        on u.id_catastro = p.id_catastro
       and u.rol = bc.rol_predio
       and u.tiene_bien_comun = 1
 where p.id_catastro = 13
   and p.tipo = 'BC'
 group by 1, 2, 3;

insert into av30_catastro_ext.unidades_bc (
       id_catastro,
       rol,
       tipo,
       num_unidades
)
select p.id_catastro,
       p.rol,
       p.tipo,
       sum(ubc.num_unidades)
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_predio = p.rol
  join av30_catastro_ext.unidades_bc ubc 
        on ubc.id_catastro = p.id_catastro
       and ubc.rol = bc.rol_bien_comun 
 where p.id_catastro = 13
   and p.tiene_bien_comun = 1
 group by 1, 2, 3;

-- 14/11/2025

-- archivo para Giovanni
select m.rol
  from av30_muestras.muestra m
  join av30_catastro.predio p
        on p.id_catastro = 14
       and p.rol = m.rol
       and p.tipo = 'RI'
  left join av30_catastro.linea l
        on l.id_catastro = p.id_catastro 
       and l.rol = p.rol 
       and l.tipo_construccion = 1
 where l.rol is null
 order by 1 
  into outfile 'E:/mysql-8.0.43-winx64/load/predios_sin_construccion.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- sincronizacion de muestras entre servidores

select rol,
       tipo_muestra,
       valor
  from av30_muestras.muestra
  into outfile 'E:/mysql-8.0.43-winx64/load/muestras.csv' 
fields terminated by ';' 
lines terminated by '\n';

create table av30_muestras.muestra (
    rol varchar(15) not null,
    tipo_muestra varchar(5),
    valor decimal(20,6) not null,
    primary key (rol)
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/muestras.csv'
into table av30_muestras.muestra
character set latin1
fields terminated by ';'
lines terminated by '\n' (
    rol,
    tipo_muestra,
    valor
);

-- 17/11/2025

alter table av30_general.caso_excepcional add usa_factor_reportado decimal(1,0);

update av30_general.caso_excepcional 
   set usa_factor_reportado = 1 
 where codigo in ('91', '92');

-- actualizacion tipo predio (hay varios BCs que no tienen la marca BC)
-- TODO: automatizar correccion de BCs en catastro: si tienen # predio > 90000 y destino = K entonces tipo = 'BC'

update av30_catastro.predio p 
  join av30_catastro.predio p0
        on p0.id_catastro = 12
       and p0.rol = p.rol
       and p0.tipo_bak is not null
   set p.tipo_bak = p.tipo,
       p.tipo = p0.tipo
 where p.id_catastro = 14
   and p.tipo <> p0.tipo;

update av30_catastro.predio p 
   set p.tipo_bak = p.tipo,
       p.tipo = 'BC'
 where p.id_catastro = 14
   and p.rol = '053010632590001';

-- 18/11/2025

create table avaluo30.linea_cca (
    dr varchar(100),
    cod_comuna_actual varchar(5),
    comuna_actual varchar(100),
    manzana varchar(5),
    num_predio varchar(5),
    rol varchar(15),
    tipo_predio varchar(5),
    cod_ah varchar(6),
    piso_maximo_catastro int,
    piso_maximo_corregido int,
    tipo_linea varchar(5),
    num_linea int,
    factor_pisos decimal(10,6),
    avaluo decimal(20),
    primary key (rol, tipo_linea, num_linea)
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/lineas_1065.csv'
into table avaluo30.linea_cca
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    dr,
    cod_comuna_actual,
    comuna_actual,
    manzana,
    num_predio,
    rol,
    tipo_predio,
    cod_ah,
    @piso_maximo_catastro,
    @piso_maximo_corregido,
    tipo_linea,
    num_linea,
    factor_pisos,
    avaluo
) set 
    piso_maximo_catastro = nullif(trim(@piso_maximo_catastro), ''),
    piso_maximo_corregido = nullif(trim(@piso_maximo_corregido), '');

select 'rol CNP',
       'avaluo'
 union all
select *
  from (
select a.rol, a.avaluo
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
  join av30_muestras.muestra m
        on m.rol = a.rol
 where s.eac = '19'
   and s.simulacion = 28
 order by 1
) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim28.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- terreno
create table avaluo30.dif_terreno as
select a.rol,
       a.num_linea,
       a.avaluo avaluo_tasaciones,
       lt.avaluo avaluo_estudio_cca
  from avaluo30.linea_tasaciones lt
  join av30_proceso.proceso s 
        on s.eac = '19'
       and s.simulacion = 28
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = lt.rol
       and a.tipo = lt.tipo_linea
       and a.num_linea = lt.num_linea
 where lt.tipo_linea = 'TN'
   and coalesce(lt.avaluo, 0) <> coalesce(a.avaluo, 0);

alter table avaluo30.dif_terreno add situacion varchar(100);

update avaluo30.dif_terreno d
  join av30_proceso.proceso s 
        on s.eac = '19'
       and s.simulacion = 28
  join av30_simulacion.linea l 
        on l.id_proceso = s.id_avaluo
       and l.rol = d.rol
       and l.tipo_terreno = 1
       and l.num_linea = d.num_linea
  join avaluo30.linea_tasaciones lcca
        on lcca.rol = d.rol 
       and lcca.tipo_linea = l.tipo 
       and lcca.num_linea = l.num_linea
   set d.situacion = 'diferente area homogenea'
 where lcca.cod_ah <> l.cod_ah;

-- construccion
create table avaluo30.dif_construccion as
select a.rol,
       a.num_linea,
       a.avaluo avaluo_tasaciones,
       lt.avaluo avaluo_estudio_cca
  from avaluo30.linea_tasaciones lt
  join av30_proceso.proceso s 
        on s.eac = '19'
       and s.simulacion = 28
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = lt.rol
       and a.tipo = lt.tipo_linea
       and a.num_linea = lt.num_linea
 where lt.tipo_linea = 'CO'
   and coalesce(lt.avaluo, 0) <> coalesce(a.avaluo, 0);

alter table avaluo30.dif_construccion add situacion varchar(100);

-- 19/11/2025

alter table av30_proceso.param_proceso add min_coef_superficie decimal(5,2);

-- 20/11/2025

alter table av30_param_construccion.coef_construccion_ml
    add cls_dest_estacionamiento decimal(20,15) not null;

alter table av30_param_construccion.coef_construccion_ml
    add cls_dest_bodega_habitacional decimal(20,15) not null;

alter table av30_param_construccion.coef_construccion_ml
    add cls_unidades_en_bc decimal(20,15) not null;

alter table av30_param_construccion.coef_construccion_ml
    add avl_calidad decimal(20,15) not null;

ALTER TABLE `av30_param_construccion`.`coef_construccion_ml` 
CHANGE COLUMN `cls_dest_estacionamiento` `cls_dest_estacionamiento` DECIMAL(20,15) NOT NULL AFTER `cls_dest_equipamiento`,
CHANGE COLUMN `cls_zona_no_rm` `cls_zona_centro` DECIMAL(20,15) NOT NULL ;

ALTER TABLE `av30_param_construccion`.`coef_construccion_ml` 
CHANGE COLUMN `cls_dest_bodega_habitacional` `cls_dest_bodega_habitacional` DECIMAL(20,15) NOT NULL AFTER `cls_calidad_dummy`;

ALTER TABLE `av30_param_construccion`.`coef_construccion_ml` 
CHANGE COLUMN `avl_num_pisos` `avl_num_pisos` DECIMAL(20,15) NOT NULL AFTER `avl_mtrl_prefabricado`;

ALTER TABLE `av30_param_construccion`.`coef_construccion_ml` 
DROP COLUMN `avl_mtrl_otros`,
CHANGE COLUMN `avl_calidad` `avl_calidad` DECIMAL(20,15) NOT NULL AFTER `avl_intercepto`;

-- se actualiza predio.superficie_terreno para padres,
-- estaba calculado en pocos casos...
update av30_catastro.predio pr
  join (
select p.rol,
       sum(l.superficie) superficie
  from av30_catastro.predio p
  join av30_catastro.predio h
        on h.id_catastro = 25
       and h.tipo = 'PA'
       and h.rol_padre = p.rol
  join av30_catastro.linea l
        on l.id_catastro = 25
       and l.rol = h.rol
       and l.tipo_terreno = 1
 where p.id_catastro = 25
   and p.tipo = 'RP'
   and p.superficie_terreno is null
 group by 1) t
        on t.rol = pr.rol
   set pr.superficie_terreno = t.superficie
 where pr.id_catastro = 25
   and pr.tipo = 'RP'
   and pr.superficie_terreno is null;

select p.rol,
       p.superficie,
       p.superficie_terreno
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id
 where c.id = 25
   and coalesce(p.superficie, 0) <> coalesce(p.superficie_terreno, 0)
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/inconsistencias_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 21/11/2025

-- bodega habitacional
update av30_param_construccion.destino_ml set cod_destino_ml = 'B' where cod_destino = 'L';
-- estacionamiento
update av30_param_construccion.destino_ml set cod_destino_ml = 'Z' where cod_destino = 'Z';

-- 24/11/2025

alter table av30_proceso.proceso add id_param_sin_coef_altura mediumint;

-- 25/11/2025

update av30_catastro.predio p
   set p.tiene_bien_comun = null
 where p.id_catastro = 14
   and p.tipo = 'BC'
   and p.tiene_bien_comun = 1
   and p.cod_destino = 'K'
   and substr(p.rol, 11, 1) = '9';

select m.rol,
       p.cod_comuna,
       d0.cod_ah,
       d1.cod_ah,
       v0.valor
  from av30_muestras.muestra m
  join av30_catastro.predio p
        on p.id_catastro = 14
       and p.rol = m.rol
  join av30_param_terreno.datos_terreno_predio d0
        on d0.id_param = 35719 -- anterior
       and d0.rol = m.rol 
  join av30_param_terreno.datos_terreno_predio d00
        on d00.id_param = 35718 -- anterior
       and d00.rol = m.rol 
       and d00.cod_ah = d0.cod_ah
  join av30_param_terreno.datos_terreno_predio d1
        on d1.id_param = 35724 -- actual
       and d1.rol = m.rol 
  join av30_param_terreno.datos_terreno_predio d10
        on d10.id_param = 35723 -- actual
       and d10.rol = m.rol 
       and d10.cod_ah = d1.cod_ah
  join av30_param_terreno.valor_terreno v0
        -- on v.id_param = 35725 -- actual
        on v0.id_param = 35720 -- anterior
       and v0.cod_comuna = p.cod_comuna 
       and v0.cod_ah = d0.cod_ah
  left join av30_param_terreno.valor_terreno v1
        on v1.id_param = 35725 -- actual
       and v1.cod_comuna = p.cod_comuna 
       and v1.cod_ah = d1.cod_ah
 where m.sin_valor_terreno = 1
   and m.sin_valor_terreno_bak = 0
   and v1.valor is null
 order by 1, 2, 3
  into outfile 'E:/mysql-8.0.43-winx64/load/predios_sin_valor_terreno.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- revisando predios que dejan de tener valor de terreno
create table avaluo30.predios_sin_valor_terreno as
select p0.rol,
       p.tipo,
       p.tiene_bien_comun
  from av30_simulacion.cp_predio p0
  join av30_catastro.predio p
        on p.id_catastro = 14
       and p.rol = p0.rol 
  left join av30_simulacion.cp_predio p1 
        on p1.id_conjunto_predios = 103
       and p1.rol = p0.rol 
 where p0.id_conjunto_predios = 99
   and p1.rol is null;

alter table avaluo30.predios_sin_valor_terreno add primary key (rol);

update avaluo30.predios_sin_valor_terreno pst
  join av30_catastro.predio p
        on p.id_catastro = 14
       and p.rol = pst.rol 
  join av30_param_terreno.datos_terreno_predio d0
        on d0.id_param = 35719 -- anterior
       and d0.rol = p.rol 
  left join av30_param_terreno.datos_terreno_predio d1
        on d1.id_param = 35724 -- actual
       and d1.rol = p.rol 
  join av30_param_terreno.valor_terreno v0
        on v0.id_param = 35720 -- anterior
       and v0.cod_comuna = p.cod_comuna 
       and v0.cod_ah = d0.cod_ah
  left join av30_param_terreno.valor_terreno v1
        on v1.id_param = 35725 -- actual
       and v1.cod_comuna = p.cod_comuna 
       and v1.cod_ah = d1.cod_ah
   set pst.situacion = 'sin valor de terreno'
 where v1.valor is null;

select situacion,
       count(*)
  from avaluo30.predios_sin_valor_terreno
 group by 1
 order by 1; 

-- simplificado, no considera dobles lineas...
-- (pero ya esta verificado, no tienen dobles lineas)
update avaluo30.predios_sin_valor_terreno pst
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 14
       and bc.rol_predio = pst.rol
  join av30_catastro.predio b
        on b.id_catastro = 14
       and b.rol = bc.rol_bien_comun 
  join av30_param_terreno.datos_terreno_predio d 
        on d.id_param = 35724 
       and d.rol = b.rol 
  left join av30_param_terreno.valor_terreno v 
        on v.id_param = 35725
       and v.cod_comuna = b.cod_comuna 
       and v.cod_ah = d.cod_ah
   set pst.situacion = 'tiene BC con linea en AH sin valor'
 where pst.situacion is null
   and pst.tiene_bien_comun = 1
   and v.valor is null
   and exists (
select 1 
  from av30_catastro.linea l
 where l.id_catastro = 14
   and l.rol = b.rol
   and l.tipo_terreno = 1
);

-- pendiente revisar predios padre

-- 02/12/2025:

RENAME TABLE av30_param_construccion.factor_pisos TO av30_param_construccion.zz_factor_pisos;

insert into av30_param_construccion.factor_pisos(
       id_param,
       cod_clase,
       calidad, 
       piso_desde,
       piso_hasta,
       factor
)
select id_param,
       cod_clase,
       calidad, 
       piso_desde,
       piso_hasta,
       factor
  from av30_param_construccion.zz_factor_pisos
 where cod_clase <> '*';

insert into av30_param_construccion.factor_pisos(
       id_param,
       piso_desde,
       factor
) 
select id_param,
       piso_desde,
       factor
  from av30_param_construccion.zz_factor_pisos
 where cod_clase = '*'
   and calidad = 1;

select p.cod_comuna,
       p.manzana,
       p.num_predio,
       case p.tipo 
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           when 'BC' then 'bien comun'
       end as tipo,
       round(p.superficie_agregada),
       a2.avaluo_terreno,
       a3.avaluo_terreno,
       round(a2.avaluo_terreno / p.superficie_agregada) valor_unitario_s2,
       round(a3.avaluo_terreno / p.superficie_agregada) valor_unitario_s3
  from av30_proceso.proceso s2
  join av30_proceso.proceso s3
        on s3.eac = '19'
       and s3.simulacion = 1093
  join av30_catastro.predio p
        on p.id_catastro = s2.id_catastro 
       and p.tipo in ('RI', 'RP', 'BC') 
       and p.superficie_agregada > 0
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna 
       and c.nombre in ('ESTACION CENTRAL', 'LAS CONDES', 'NUNOA')
  join av30_simulacion.predio_avaluo a2
        on a2.id_proceso = s2.id_avaluo 
       and a2.rol = p.rol 
  join av30_simulacion.predio_avaluo a3
        on a3.id_proceso = s3.id_avaluo 
       and a3.rol = p.rol 
 where s2.eac = '19'
   and s2.simulacion = 1092
 order by 1, 2, 3
  into outfile 'E:/mysql-8.0.43-winx64/load/sim_1092_1093.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 09/12/2025

load data infile '/Users/Shared/avaluos_final_v1.csv'
into table avaluo30.avaluo_alges
character set latin1
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(
    rol,
    @avaluo_simple,
    @avaluo_pp,
    @avaluo_sii,
    @valor_muestra_uf,
    @valor_peso
)
set avaluo_simple = nullif(@avaluo_simple, 0),
    avaluo_pp = nullif(@avaluo_pp, 0),
    avaluo_sii = nullif(@avaluo_sii, 0),
    valor_muestra_uf = nullif(@valor_muestra_uf, 0),
    valor_peso = nullif(@valor_peso, 0);

update avaluo30.avaluo_alges
   set rol = lpad(rol, 15, '0')
 where length(rol) = 14;

insert into av30_simulacion.cp_predio(
    id_conjunto_predios,
    rol
)
select 343, p.rol
  from av30_general.direccion_regional dr
  join av30_general.comuna c 
        on c.cod_direccion_regional = dr.codigo
  join av30_catastro.predio p
        on p.id_catastro = 13
       and p.cod_comuna = c.codigo 
  join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = p.id_catastro
       and pm.rol = p.rol 
       and pm.piso_maximo > 1
 where dr.nombre like 'STGO%';

-- 16/12/2025

select a.*
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo_bc a
        on a.id_proceso = s.id_avaluo
 where s.eac = '19'
   and s.simulacion in (50, 51)
 order by a.id_proceso,
       a.rol;

update av30_simulacion.predio_avaluo_bc a
  join av30_proceso.proceso s on s.eac = '19' and s.simulacion in (50, 51)
   set a.avaluo_construccion = a.avaluo - coalesce(a.avaluo_terreno, 0)
 where a.id_proceso = s.id_avaluo
   and a.avaluo_construccion + a.avaluo_terreno <> a.avaluo;

update av30_simulacion.predio_avaluo a
  join av30_proceso.proceso s on s.eac = '19' and s.simulacion in (50, 51)
  join av30_simulacion.predio_avaluo_bc bc 
        on bc.id_proceso = s.id_avaluo 
       and bc.rol = a.rol 
   set a.avaluo_bienes_comunes_terreno = bc.avaluo_terreno,
       a.avaluo_bienes_comunes_construccion = bc.avaluo_construccion
 where a.id_proceso = s.id_avaluo;

-- 17/12/2025

ALTER TABLE av30_simulacion.predio_avaluo_bc DROP COLUMN avaluo_construccion;
ALTER TABLE av30_simulacion.predio_avaluo_bc add avaluo_construccion decimal(20,0) as (avaluo - avaluo_terreno);

alter table av30_catastro_ext.piso_maximo add piso_maximo_bc0 decimal(3,0);

update av30_catastro_ext.piso_maximo 
   set piso_maximo_bc0 = piso_maximo_bc,
       piso_maximo_bc = null
 where piso_maximo_bc is not null;

-- 18/12/2025

select cm.codigo cod_comuna,
       cm.nombre comuna,
       p.rol,
       p.manzana,
       p.num_predio,
       case p.tipo 
            when 'RI' then 'individual'
            when 'RP' then 'padre'
            when 'PA' then 'hijo'
            when 'BC' then 'bien comun'
            else ''
       end as tipo,
       coalesce(p.tiene_bien_comun, 0) tiene_bien_comun,
       coalesce(p.piso_maximo, '') piso_maximo_catastro,
       coalesce(pm.piso_maximo, 0) piso_maximo_corregido
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id
  join av30_general.comuna cm
        on cm.codigo = p.cod_comuna
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = c.id
       and pm.rol = p.rol
 where c.id = 26
 order by 1, 3
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/piso_maximo.csv' 
fields terminated by ';' 
 lines terminated by '\n';

create table avaluo30.lineas_terreno_sin_avaluo as
select p.rol,
       l.num_linea
  from av30_proceso.proceso s
  join av30_simulacion.linea l 
        on l.id_proceso = s.id_avaluo
       and l.tipo_terreno = 1
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.rol = l.rol 
  join av30_muestras.muestra m
        on m.rol = l.rol
  left join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.eac = '19'
   and s.simulacion = 40
   and coalesce(a.avaluo, 0) = 0; 

-- se colo un padre!
select *
  from avaluo30.lineas_terreno_sin_avaluo s
  join av30_catastro.predio p
        on p.id_catastro = 26
       and p.rol = s.rol
       and p.tipo = 'RP';

delete from avaluo30.lineas_terreno_sin_avaluo
 where rol = '122050500500211';

update av30_proceso.param_compuesto
   set activo = 0
 where id = 412;

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion
) values (
    'bam',
    now(),
    '19',
    1,
    'BAM 18/12/2025'
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/42/BAM_RS_20252.txt'
into table av30_param_giro.bam
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    @comuna,
    @manzana,
    @predio,
    @periodo,
    contribucion_neta
)
set id_param = 508,
    contribucion_adicional = 0,
    contribucion_sobretasa = 0;

update av30_param_giro.bam b
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = b.rol
   set b.rol = rcc.rol_cnp
 where b.id_param = 508;

-- 19/12/2025

insert into avaluo30.linea_construccion_avaluo (
    id_proceso,
    rol,
    num_linea,
    avaluo_alges,
    avaluo_sii
)
select s.id,
       l.rol,
       l.num_linea,
       aml.avaluo avaluo_alges,
       a.avaluo avaluo_sii
  from av30_proceso.proceso s
  join av30_simulacion.linea l 
        on l.id_proceso = s.id_avaluo 
       and l.tipo_construccion = 1
  left join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join av30_simulacion.linea_avaluo_ml aml
        on aml.id_proceso = s.id_avaluo
       and aml.rol = l.rol
       and aml.num_linea = l.num_linea
 where s.eac = '19'
   and s.simulacion in (50, 51, 53, 54);

insert into avaluo30.predio_construccion_avaluo (
    id_proceso,
    rol,
    num_lineas_alges,
    num_lineas_sii,
    avaluo_alges,
    avaluo_sii,
    avaluo_alges_bc,
    avaluo_sii_bc
)
select id_proceso,
       rol,
       sum(case when tipo = 'A' then 1 else 0 end),
       sum(case when tipo = 'S' then 1 else 0 end),
       coalesce(sum(avaluo_alges), 0),
       coalesce(sum(avaluo_sii_usado), 0),
       0,
       0
  from avaluo30.linea_construccion_avaluo
 group by 1, 2;

-- no hay result set, verificamos que avaluo_alges + avaluo_sii = avaluo_construccion
select s.simulacion,
       a.rol,
       pa.num_lineas_alges,
       pa.num_lineas_sii,
       pa.avaluo_alges,
       pa.avaluo_sii,
       pa.avaluo,
       a.avaluo_construccion,
       a.avaluo_bienes_comunes_construccion
  from av30_proceso.proceso s 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
  join avaluo30.predio_construccion_avaluo pa
        on pa.id_proceso = s.id_avaluo
       and pa.rol = a.rol 
 where s.eac = '19'
   and s.simulacion in (53, 54)
   and coalesce(pa.avaluo, 0) <> coalesce(a.avaluo_construccion, 0);

-- ahora el prorrateo
update avaluo30.predio_construccion_avaluo pa
  join (
select s.id as id_proceso,
       p.rol,
       coalesce(round(sum(pc.avaluo_alges * bc.factor_prorrateo), 0)) avaluo_alges_bc,
       coalesce(round(sum(pc.avaluo_sii * bc.factor_prorrateo), 0)) avaluo_sii_bc
  from av30_proceso.proceso s 
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
       and bc.rol_predio = p.rol
  join av30_catastro.predio b
        on b.id_catastro = s.id_catastro
       and b.rol = bc.rol_bien_comun 
       and b.tipo = 'BC'
  join avaluo30.predio_construccion_avaluo pc
        on pc.id_proceso = s.id_avaluo
       and pc.rol = b.rol
 where s.eac = '19'
   and s.simulacion in (53, 54)
 group by 1, 2
  ) t 
        on t.id_proceso = pa.id_proceso
       and t.rol = pa.rol  
   set pa.avaluo_alges_bc = t.avaluo_alges_bc,
       pa.avaluo_sii_bc = t.avaluo_sii_bc;

select pm.piso_maximo,
       count(*),
       avg((coalesce(aa.avaluo_construccion) + coalesce(aa.avaluo_bienes_comunes_construccion, 0)) /
           (coalesce(ab.avaluo_construccion) + coalesce(ab.avaluo_bienes_comunes_construccion, 0))) razon_avg,
       sum(coalesce(aa.avaluo_construccion) + coalesce(aa.avaluo_bienes_comunes_construccion, 0)) /
       sum(coalesce(ab.avaluo_construccion) + coalesce(ab.avaluo_bienes_comunes_construccion, 0)) razon_avg_pond
  from av30_proceso.proceso sa
  join av30_proceso.proceso sb
        on sb.eac = '19'
       and sb.simulacion = 56
  join av30_catastro.predio p
        on p.id_catastro = sa.id_catastro
	   and p.tipo in ('RI', 'RP')
  join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = sa.id_catastro
	   and pm.rol = p.rol
  join av30_simulacion.predio_avaluo aa
        on aa.id_proceso = sa.id_avaluo
	   and aa.rol = p.rol
  join av30_simulacion.predio_avaluo ab
        on ab.id_proceso = sb.id_avaluo
	   and ab.rol = p.rol
 where sa.eac = '19'
   and sa.simulacion = 55
 group by 1
 order by 1
  into outfile '/Users/Shared/factor_construccion_altura_alges.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 22/12/2025

create table avaluo30.afectos_41_42 as
select s.simulacion,
       p.rol,
       p.cod_destino,
       cs.sin_alza_gradual,
       cs.neta_calc,
       cs.adicional_calc,
       cs.sobretasa_calc,
       cs.neta_bam,
       cs.adicional_bam,
       cs.sobretasa_bam,
       cs.neta,
       cs.adicional,
       cs.sobretasa,
       cs.total,
       cs.concepto
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
       -- and p.cod_destino = 'H'
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id_avaluo
       and cs.rol = p.rol
       and cs.cuota = 1
       and cs.total > 0
 where s.eac = '19'
   and s.simulacion between 41 and 42;

alter table avaluo30.afectos_41_42 add primary key (simulacion, rol);

alter table avaluo30.afectos_41_42 add en_ambas_sim decimal(1);
alter table avaluo30.afectos_41_42 add situacion varchar(500);

update avaluo30.afectos_41_42 p42
  join avaluo30.afectos_41_42 p41
        on p41.simulacion = 41
       and p41.rol = p42.rol 
   set p42.en_ambas_sim = 1
 where p42.simulacion = 42;

update avaluo30.afectos_41_42 p41
  join avaluo30.afectos_41_42 p42
        on p42.simulacion = 42
       and p42.rol = p41.rol 
   set p41.en_ambas_sim = 1
 where p41.simulacion = 41;

update avaluo30.afectos_41_42
   set en_ambas_sim = 0
 where en_ambas_sim is null;

alter table avaluo30.afectos_41_42 add index idx_afas(en_ambas_sim, simulacion);
alter table avaluo30.afectos_41_42 add index idx_afsi(situacion, simulacion);

update avaluo30.afectos_41_42 af
  join av30_proceso.proceso s 
        on s.eac = '19'
       and s.simulacion = 41
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = af.rol
       and a.avaluo = 0
   set situacion = 'avaluo sim anterior = 0'
 where af.simulacion = 42
   and af.en_ambas_sim = 0;

update avaluo30.afectos_41_42 af
  join av30_proceso.proceso s41 
        on s41.eac = '19'
       and s41.simulacion = 41
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s41.id_avaluo
       and a.rol = af.rol
  join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s41.id_avaluo
       and e.rol = af.rol
       and e.tipo_avaluo_exento = 'PLEDE'
   set af.situacion = 'exento sim anterior por plenos derechos'
 where af.simulacion = 42
   and af.en_ambas_sim = 0
   and af.situacion is null;

select case when cod_destino = 'H' then 'habitacional' else 'no habitacional' end destino,
       situacion,
       count(*)
  from avaluo30.afectos_41_42
 where simulacion = 42
   and en_ambas_sim = 0
 group by 1, 2
 order by 1, 2;

-- los que pasan de exento (vigente) a afecto
select 'cod_comuna',
       'comuna',
       'rol CNP',
       'manzana',
       'predio',
       'avaluo',
       'avaluo exento',
       'tipo avaluo exento',
       'avaluo afecto',
       'cuota sin alza gradual',
       'cuota neta calculada',
       'cuota adicional calculada',
       'cuota sobretasa calculada',
       'cuota neta BAM',
       'cuota adicional BAM',
       'cuota sobretasa BAM',
       'cuota neta',
       'cuota adicional',
       'cuota sobretasa',
       'cuota total',
       'concepto'
 union all 
select *
  from (
select p.cod_comuna,
       cm.nombre comuna,
       cs.rol,
       p.manzana,
       p.num_predio,
       a.avaluo,
       coalesce(e.avaluo_exento, 0) avaluo_exento,
       coalesce(e.tipo_avaluo_exento, ''),
       a.avaluo - coalesce(e.avaluo_exento, 0) avaluo_afecto,
       cs.sin_alza_gradual,
       cs.neta_calc,
       cs.adicional_calc,
       cs.sobretasa_calc,
       coalesce(cs.neta_bam, ''),
       coalesce(cs.adicional_bam, ''),
       coalesce(cs.sobretasa_bam, ''),
       cs.neta,
       cs.adicional,
       cs.sobretasa,
       cs.total,
       cs.concepto
  from av30_proceso.proceso s
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_general.comuna cm 
        on cm.codigo = p.cod_comuna
  join av30_catastro.cuota c
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.total = 0
  join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id
       and cs.rol = p.rol
       and cs.cuota = 1
       and cs.total > 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
 where s.eac = '19'
   and s.simulacion = 43
 order by p.cod_comuna, p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/exentos_a_afectos_sim43.csv' 
fields terminated by ';' 
lines terminated by '\n';

-- TODO: llevar lo que sigue a reportes en app python (cmd line)
-- resultado general simulaciones
select s.simulacion,
       s.descripcion,
       count(*),
       sum(round(p.avaluo_terreno * ipc.factor_actualizacion)),
       sum(round(p.avaluo_construccion * ipc.factor_actualizacion)),
       sum(round(p.avaluo_global * ipc.factor_actualizacion)),
       sum(round(p.avaluo * ipc.factor_actualizacion)),
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion),
       sum(a.avaluo_global),
       sum(a.avaluo_bienes_comunes_terreno),
       sum(a.avaluo_bienes_comunes_construccion),
       sum(a.avaluo)
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
       and p.cod_destino = 'H'
       and p.ano_vigencia_desde < eac.ano  
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221
       and ipc.moneda2 = 20252 
 where s.eac = '19' 
   and s.simulacion between 40 and 44
 group by 1, 2;

select s.simulacion,
       -- s.descripcion,
       s.id,
       s.id_avaluo,
       coalesce(s.tasa_baja, pp.tasa_habitacional_tramo1) tasa1,
       s.tasa tasa2,
       count(*),
       sum(cs.cuota_sin_alza_gradual) cuota_comparacion,
       sum(cs2.neta) cuota_simulacion_neta,
       (sum(cs2.neta) / sum(cs.cuota_sin_alza_gradual) - 1) * 100 as variacion_giro
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < 2026
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = s.id_catastro
       and ccs.activo = 1
  left join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
       and cs.rol = p.rol
  left join av30_simulacion.cuota_semestral cs2
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
       and cs2.cuota = 1
 where s.eac = '19'
   and s.simulacion between 47 and 50
 group by 1, 2, 3, 4, 5
 order by 1;

-- # predios, # predios afectos
-- TODO: revisar inconsistencia con SAS, tal vez SAS omita futuros
select s.simulacion,
       count(*) total,
       sum(case when p.cod_destino = 'H' then 1 else 0 end) habitacional
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < eac.ano  
       -- and p.cod_destino = 'H'
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id_avaluo
       and cs.rol = p.rol
       and cs.cuota = 1
       and cs.total > 0
 where s.eac = '19'
   and s.simulacion between 40 and 44
 group by 1
 order by 1;
