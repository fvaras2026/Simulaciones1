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
       c.nombre comuna,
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
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
 where d.id_proceso = 35409
 order by abs(d.av_sim - d.av_cat) desc
 limit 100
  into outfile 'E:/mysql-8.0.43-winx64/load/dif_avaluo.csv' 
fields terminated by ';' 
 lines terminated by '\n';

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
