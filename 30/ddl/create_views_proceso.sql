use avaluo30;

-- comparacion ultimas simulaciones av20 y av30, para chequear consistencia
drop view if exists avaluo30.v_check cascade;

drop view if exists avaluo30.v_proceso_export cascade;
drop view if exists avaluo30.v_proceso_param cascade;
drop view if exists avaluo30.v_simulaciones_prueba cascade;
drop view if exists avaluo30.v_simulaciones_varias cascade;
drop view if exists avaluo30.v_tarea cascade;
drop view if exists avaluo30.v_ultima_simulacion cascade;
drop view if exists avaluo30.v_ultimo_catastro cascade;


-- TODO: mover los create table a archivo de creacion de tablas!

create table avaluo30.ultima_simulacion (
    id_proceso mediumint not null,
    primary key (id_proceso)
);

create table avaluo30.proceso_export (
    id_proceso mediumint not null,
    primary key (id_proceso)
);

create table avaluo30.tarea
(
    id int not null auto_increment,
    id_proceso mediumint not null,
    cod_comuna varchar(5) not null,
    tarea varchar(500) not null,
    inicio datetime(3) not null,
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id),
    unique (id_proceso, cod_comuna, tarea)
);

create view avaluo30.v_ultima_simulacion as
select s.* 
  from av30_proceso.proceso s 
  join (select max(id_proceso) id_proceso from avaluo30.ultima_simulacion) u
        on (u.id_proceso is null or s.id <= u.id_proceso)
 where binary s.tipo = 'simulacion' 
 order by s.id desc 
 limit 1;

create view avaluo30.v_ultimo_catastro as
select s.* 
  from av30_proceso.proceso s 
 where binary s.tipo = 'catastro' 
 order by s.id desc 
 limit 1;

/*
create view avaluo30.v_proceso_export as
select s.*
  from av30_proceso.proceso s
  left join avaluo30.proceso_export exp
        on exp.id_proceso = s.id
  left join avaluo30.v_ultima_simulacion u
        on u.id = s.id
 where exp.id_proceso is not null
    or (exp.id_proceso is null and u.id is not null);
*/

create view avaluo30.v_proceso_export as
select s.*
  from av30_proceso.proceso s
  join avaluo30.proceso_export exp
        on exp.id_proceso = s.id;

/*
create view v_proceso_param as
select id,
       id_catastro,
       id_avaluo,
       tipo,
       simulacion,
       descripcion,
       cuota_base_minima,
       factor_terreno,
       factor_construccion,
       exencion_plenos_derechos, -- monto para exencion total, ley 17.235
       tipo_moneda_construccion,
       monto_uf,
       moneda_terreno,
       moneda_construccion,
       moneda_simulacion,
       usa_datos_catastro,
       calcula_factor_frente_fondo,
       calcula_contribuciones,
       -- calcula_cuota_comparacion,
       ano_depreciacion
  from av30_proceso.proceso;
*/

create view avaluo30.v_proceso_param as
select s.id,
       s.simulacion,
       s.eac,
       s.descripcion,
       s.nombre,
       t.avaluo1,
       t.tasa1,
       t.avaluo2,
       t.tasa2,
       coalesce(pp.factor_terreno, s.factor_terreno) ajuste_terreno,
       coalesce(pp.factor_construccion, s.factor_construccion) ajuste_construccion,
       coalesce(pp.beneficio_casa_patronal, s.beneficio_casa_patronal) beneficio_casa_patronal,
       e.ano ano_eac,
       coalesce(c.moneda1_nombre, av30_general.nombre_moneda(e.moneda)) moneda_eac,
       coalesce(c.moneda2_nombre, av30_general.nombre_moneda(pp.moneda_simulacion)) moneda_simulacion,
       coalesce(c.factor_actualizacion, 1.000000) ipc_eac_simulacion
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac e
        on e.eac = s.eac
  join av30_param_giro.tasas t
        on t.id_proceso = s.id 
       and t.cod_comuna = '01101' -- comuna cualquiera, no exenta
       and t.cod_destino = 'P'    -- destino cualquiera
  left join av30_general.cambio_moneda c
        on c.moneda1 = e.moneda
       and c.moneda2 = case when pp.id is null then s.moneda_simulacion else pp.moneda_simulacion end
 order by s.id;
 
create view avaluo30.v_check as
select a2.id idp2,
       a31.id idp3,
       a2.cnt cnt2,
       a31.cnt cnt31,
       a32.cnt cnt32,
       a2.a a2,
       a31.a a3,
       a2.e e2,
       a31.e e3,
       a2.c1 c21,
       a31.c1 c31,
       a2.c2 c22,
       a32.c2 c32,
       case when a2.cnt = a31.cnt and a2.cnt = a32.cnt then 'ok' else 'dif' end c_cnt,
       case when a2.a = a31.a then 'ok' else 'dif' end a,
       case when a2.e = a31.e then 'ok' else 'dif' end e,
       case when a2.c1 = a31.c1 then 'ok' else 'dif' end c_c1,
       case when a2.c2 = a32.c2 then 'ok' else 'dif' end c_c2
  from (
select s.id, count(*) cnt, sum(p.avaluo_total) a, sum(p.avaluo_exento) e, sum(c.cuota1) c1, sum(c.cuota2) c2
  from avaluo20.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
 group by s.id) a2
 cross join (
select s.id, count(*) cnt, sum(a.avaluo) a, sum(e.avaluo_exento) e, sum(c.total) c1
  from avaluo30.v_ultima_simulacion s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = a.rol
       and c.cuota = 1
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id
	   and e.rol = a.rol
 group by s.id) a31
 cross join (
select count(*) cnt, sum(c.total) c2
  from avaluo30.v_ultima_simulacion s
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.cuota = 2) a32;

create view avaluo30.v_tarea as
select * 
  from avaluo30.tarea 
 order by id desc 
 limit 10;

create view avaluo30.v_simulaciones_varias as
select s.simulacion,
       s.descripcion,
       sum(case when coalesce(c.cuota, 1) = 1 then 1 else 0 end) cnt,
       sum(case when coalesce(c.cuota, 1) = 1 then a.avaluo else 0 end) avaluo,
       sum(case when coalesce(c.cuota, 1) = 1 then e.avaluo_exento else 0 end) avaluo_exento,
       sum(c.total) giro
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = a.rol
  left join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = a.rol
 where s.id >= 261
 group by s.simulacion,
       s.descripcion
 order by s.simulacion; 

drop view if exists avaluo30.v_simulaciones_resumen_base;

create view avaluo30.v_simulaciones_resumen_base as
select s.id,
       s.simulacion, 
       s.eac,
       s.descripcion,
       eac.moneda m_eac,
       s.moneda_simulacion m_sim, 
       s.moneda_construccion m_constr, 
       s.factor_terreno f_terr, 
       s.factor_construccion f_constr, 
       sum(case when cb.es_futuro = 0 then 1 else 0 end) count_nof,
       sum(case when cb.es_futuro = 0 then round(p.avaluo_terreno * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_terreno_vig_nof,
       sum(case when cb.es_futuro = 0 then round(p.avaluo_construccion * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_construccion_vig_nof,
       sum(case when cb.es_futuro = 0 then round(p.avaluo * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_vig_nof,
       sum(case when cb.es_futuro = 0 then round(p.avaluo_exento * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_exento_vig_nof,
       sum(case when cb.es_futuro = 0 then a.avaluo_terreno else 0 end) avaluo_terreno_sim_nof,
       sum(case when cb.es_futuro = 0 then a.avaluo_construccion else 0 end) avaluo_construccion_sim_nof,
       sum(case when cb.es_futuro = 0 then a.avaluo else 0 end) avaluo_sim_nof,
       sum(case when cb.es_futuro = 0 then e.avaluo_exento else 0 end) avaluo_exento_sim_nof,
       t.avaluo1 monto_exencion,
       t.tasa1 tasa,
       count(*) cnt,
       sum(round(p.avaluo_terreno * coalesce(ipc.factor_actualizacion, 1))) avaluo_terreno_vig,
       sum(round(p.avaluo_construccion * coalesce(ipc.factor_actualizacion, 1))) avaluo_construccion_vig,
       sum(round(p.avaluo * coalesce(ipc.factor_actualizacion, 1))) avaluo_vig,
       sum(round(p.avaluo_exento * coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_vig,
       sum(a.avaluo_terreno) avaluo_terreno_sim,
       sum(a.avaluo_construccion) avaluo_construccion_sim,
       sum(a.avaluo) avaluo_sim,
       sum(e.avaluo_exento) avaluo_exento_sim,
       sum(c1.total) cuota1,
       sum(c8.total) cuota8
  from av30_proceso.proceso s
  join av30_proceso.eac
        on eac.eac = s.eac
  join av30_param_giro.tasas t
        on t.id_proceso = s.id
       and t.cod_comuna = '01101'
       and t.cod_destino = 'A'
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol 
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = p.rol 
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.cuota_semestral c1
        on c1.id_proceso = s.id
       and c1.rol = p.rol
       and c1.cuota = 1
  left join av30_simulacion.cuota_semestral c8
        on c8.id_proceso = s.id
       and c8.rol = p.rol
       and c8.cuota = 8
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where ((s.eac = '13' and s.simulacion = 0) or
        (s.eac = '16' and s.simulacion >= 0))
   -- filtro temporal
   -- and s.simulacion = 1       
 group by s.id,
       s.simulacion, 
       s.eac,
       s.descripcion,
       eac.moneda,
       s.moneda_simulacion, 
       s.moneda_construccion, 
       s.factor_terreno, 
       s.factor_construccion, 
       -- s.avaluo_vigente,
       -- s.avaluo_simulado,
       t.avaluo1,
       t.tasa1;

drop view if exists avaluo30.v_simulaciones_resumen;

create view avaluo30.v_simulaciones_resumen as
select s.simulacion, 
       s.eac,
       s.descripcion,
       s.m_eac,
       s.m_sim, 
       s.m_constr, 
       s.f_terr, 
       s.f_constr, 
       s.count_nof,
       s.avaluo_terreno_vig_nof,
       s.avaluo_construccion_vig_nof,
       s.avaluo_vig_nof,
       s.avaluo_exento_vig_nof,
       s.avaluo_terreno_sim_nof,
       s.avaluo_construccion_sim_nof,
       s.avaluo_sim_nof,
       s.avaluo_exento_sim_nof,
       s.monto_exencion,
       s.tasa,
       s.cnt,
       s.avaluo_terreno_vig,
       s.avaluo_construccion_vig,
       s.avaluo_vig,
       s.avaluo_exento_vig,
       s.avaluo_terreno_sim,
       s.avaluo_construccion_sim,
       s.avaluo_sim,
       s.avaluo_exento_sim,
       s.cuota1,
       s.cuota8
  from avaluo30.v_simulaciones_resumen_base s
  join av30_proceso.proceso p
        on p.id = s.id
 order by s.eac, s.simulacion;

drop view avaluo30.v_ultima_simulacion_resumen_base;

create view avaluo30.v_ultima_simulacion_resumen_base as
select s.id,
       s.simulacion, 
       s.eac,
       s.descripcion,
       eac.moneda m_eac,
       pp.moneda_simulacion m_sim, 
       s.moneda_construccion m_constr, 
       pp.factor_terreno f_terr, 
       pp.factor_construccion f_constr, 
       sum(case when p.ano_vigencia_desde < eac.ano then 1 else 0 end) count_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(round(p.avaluo_terreno * coalesce(ipc_eac.factor_actualizacion, 1) * coalesce(ipc_sim.factor_actualizacion, 1))) else 0 end) avaluo_terreno_vig_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(round(p.avaluo_construccion * coalesce(ipc_eac.factor_actualizacion, 1)) * coalesce(ipc_sim.factor_actualizacion, 1)) else 0 end) avaluo_construccion_vig_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(j.avaluo * coalesce(ipc_sim.factor_actualizacion, 1)) else 0 end) avaluo_vig_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(j.avaluo_exento * coalesce(ipc_sim.factor_actualizacion, 1)) else 0 end) avaluo_exento_vig_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(a.avaluo_terreno * coalesce(ipc_sim.factor_actualizacion, 1)) else 0 end) avaluo_terreno_sim_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(a.avaluo_construccion * coalesce(ipc_sim.factor_actualizacion, 1)) else 0 end) avaluo_construccion_sim_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(a.avaluo * coalesce(ipc_sim.factor_actualizacion, 1)) else 0 end) avaluo_sim_nof,
       sum(case when p.ano_vigencia_desde < eac.ano then round(e.avaluo_exento * coalesce(ipc_sim.factor_actualizacion, 1)) else 0 end) avaluo_exento_sim_nof,
       t.avaluo1 monto_exencion,
       t.tasa1 tasa,
       count(*) cnt,
       sum(round(round(p.avaluo_terreno * coalesce(ipc_eac.factor_actualizacion, 1)) * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_terreno_vig,
       sum(round(round(p.avaluo_construccion * coalesce(ipc_eac.factor_actualizacion, 1)) * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_construccion_vig,
       sum(round(j.avaluo * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_vig,
       sum(round(j.avaluo_exento * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_exento_vig,
       sum(round(a.avaluo_terreno * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_terreno_sim,
       sum(round(a.avaluo_construccion * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_construccion_sim,
       sum(round(a.avaluo * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_sim,
       sum(round(e.avaluo_exento * coalesce(ipc_sim.factor_actualizacion, 1))) avaluo_exento_sim,
       sum(case when g.cuota_sin_alza_gradual > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c1.total > 0 then 1 else 0 end) cnt_afectos_simulacion,
       sum(case when p.ano_vigencia_desde < eac.ano then cb.cuota_comparacion else 0 end) cuota_comparacion,
       sum(case when p.ano_vigencia_desde < eac.ano then c1.neta else 0 end) cuota1,
       sum(case when p.ano_vigencia_desde < eac.ano then c2.neta else 0 end) cuota2,
       sum(case when p.ano_vigencia_desde < eac.ano then c8.neta else 0 end) cuota8,
       sum(case when c1.concepto = '2' then 1 else 0 end) cnt_alza_gradual
  from avaluo30.v_ultima_simulacion s
  left join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.eac
        on eac.eac = s.eac
  join av30_param_giro.tasas t
        on t.id_proceso = s.id
       and t.cod_comuna = '01101'
       and t.cod_destino = 'A'
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.predio_avaluo_ajust j
        on j.id_proceso = s.id_catastro
       and j.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol 
  left join av30_catastro.cuota_sag g
        on g.id_proceso = s.id_catastro 
       and g.rol = p.rol
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = p.rol 
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.cuota_semestral c1
        on c1.id_proceso = s.id
       and c1.rol = p.rol
       and c1.cuota = 1
  left join av30_simulacion.cuota_semestral c2
        on c2.id_proceso = s.id
       and c2.rol = p.rol
       and c2.cuota = 2
  left join av30_simulacion.cuota_semestral c8
        on c8.id_proceso = s.id
       and c8.rol = p.rol
       and c8.cuota = 8
  left join av30_general.cambio_moneda ipc_eac -- cambio moneda desde eac base a eac
        on ipc_eac.moneda1 = eab.moneda
       and ipc_eac.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_sim
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = pp.moneda_simulacion 
 group by s.id,
       s.simulacion, 
       s.eac,
       s.descripcion,
       eac.moneda,
       s.moneda_simulacion, 
       s.moneda_construccion, 
       s.factor_terreno, 
       s.factor_construccion, 
       -- s.avaluo_vigente,
       -- s.avaluo_simulado,
       t.avaluo1,
       t.tasa1;

create view avaluo30.v_ultima_simulacion_resumen as
select s.simulacion, 
       s.eac,
       s.descripcion,
       s.m_eac,
       s.m_sim, 
       s.m_constr, 
       s.f_terr, 
       s.f_constr, 
       s.count_nof,
       s.avaluo_terreno_vig_nof,
       s.avaluo_construccion_vig_nof,
       s.avaluo_vig_nof,
       s.avaluo_exento_vig_nof,
       s.avaluo_terreno_sim_nof,
       s.avaluo_construccion_sim_nof,
       s.avaluo_sim_nof,
       s.avaluo_exento_sim_nof,
       s.monto_exencion,
       s.tasa,
       s.cnt,
       s.avaluo_terreno_vig,
       s.avaluo_construccion_vig,
       s.avaluo_vig,
       s.avaluo_exento_vig,
       s.cnt_afectos_vigente,
       s.cnt - s.cnt_afectos_vigente as cnt_exentos_vigente,
       s.avaluo_terreno_sim,
       s.avaluo_construccion_sim,
       s.avaluo_sim,
       s.avaluo_exento_sim,
       s.cnt_afectos_simulacion,
       s.cnt - s.cnt_afectos_simulacion as cnt_exentos_simulacion,
       s.cuota_comparacion,
       s.cuota1,
       s.cnt_alza_gradual,
       s.cuota2,
       s.cuota8
  from avaluo30.v_ultima_simulacion_resumen_base s
  join av30_proceso.proceso p
        on p.id = s.id
 order by s.eac, s.simulacion;

-- SNE
create view avaluo30.v_ultima_simulacion_sne as
select s.* 
  from av30_proceso.proceso s 
  join (select max(id_proceso) id_proceso from ultima_simulacion) u
        on (u.id_proceso is null or s.id <= u.id_proceso)
 where binary s.tipo = 'simulacion' 
   and s.eac = '17'
 order by s.id desc 
 limit 1;

create view avaluo30.v_ultima_simulacion_resumen_base_sne as
select s.id,
       s.simulacion, 
       s.eac,
       s.descripcion,
       eac.moneda m_eac,
       s.moneda_simulacion m_sim, 
       s.moneda_construccion m_constr, 
       s.factor_terreno f_terr, 
       s.factor_construccion f_constr, 
       sum(case when p.ano_vigencia_desde <= eac.ano then 1 else 0 end) count_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then round(p.avaluo_terreno * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_terreno_vig_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then round(p.avaluo_construccion * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_construccion_vig_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then round(j.avaluo * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_vig_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then round(j.avaluo_exento * coalesce(ipc.factor_actualizacion, 1)) else 0 end) avaluo_exento_vig_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then a.avaluo_terreno else 0 end) avaluo_terreno_sim_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then a.avaluo_construccion else 0 end) avaluo_construccion_sim_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then a.avaluo else 0 end) avaluo_sim_nof,
       sum(case when p.ano_vigencia_desde <= eac.ano then e.avaluo_exento else 0 end) avaluo_exento_sim_nof,
       t.avaluo1 monto_exencion,
       t.tasa1 tasa,
       count(*) cnt,
       sum(round(p.avaluo_terreno * coalesce(ipc.factor_actualizacion, 1))) avaluo_terreno_vig,
       sum(round(p.avaluo_construccion * coalesce(ipc.factor_actualizacion, 1))) avaluo_construccion_vig,
       sum(round(j.avaluo * coalesce(ipc.factor_actualizacion, 1))) avaluo_vig,
       sum(round(j.avaluo_exento * coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_vig,
       sum(a.avaluo_terreno) avaluo_terreno_sim,
       sum(a.avaluo_construccion) avaluo_construccion_sim,
       sum(a.avaluo) avaluo_sim,
       sum(e.avaluo_exento) avaluo_exento_sim,
       sum(case when g.cuota_sin_alza_gradual > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c1.total > 0 then 1 else 0 end) cnt_afectos_simulacion,
       sum(case when p.ano_vigencia_desde <= eac.ano then cb.cuota_comparacion else 0 end) cuota_comparacion,
       sum(case when p.ano_vigencia_desde <= eac.ano then c1.neta else 0 end) cuota1,
       sum(case when p.ano_vigencia_desde <= eac.ano then c2.neta else 0 end) cuota2,
       sum(case when p.ano_vigencia_desde <= eac.ano then c8.neta else 0 end) cuota8,
       sum(case when c1.concepto = '2' then 1 else 0 end) cnt_alza_gradual
  from avaluo30.v_ultima_simulacion_sne s
  join av30_proceso.eac
        on eac.eac = s.eac
  join av30_param_giro.tasas t
        on t.id_proceso = s.id
       and t.cod_comuna = '01101'
       and t.cod_destino = 'A'
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.predio_avaluo_ajust j
        on j.id_proceso = s.id_catastro
       and j.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol 
  left join av30_catastro.cuota_sag g
        on g.id_proceso = s.id_catastro 
       and g.rol = p.rol
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = p.rol 
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.cuota_semestral c1
        on c1.id_proceso = s.id
       and c1.rol = p.rol
       and c1.cuota = 1
  left join av30_simulacion.cuota_semestral c2
        on c2.id_proceso = s.id
       and c2.rol = p.rol
       and c2.cuota = 2
  left join av30_simulacion.cuota_semestral c8
        on c8.id_proceso = s.id
       and c8.rol = p.rol
       and c8.cuota = 8
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 group by s.id,
       s.simulacion, 
       s.eac,
       s.descripcion,
       eac.moneda,
       s.moneda_simulacion, 
       s.moneda_construccion, 
       s.factor_terreno, 
       s.factor_construccion, 
       -- s.avaluo_vigente,
       -- s.avaluo_simulado,
       t.avaluo1,
       t.tasa1;

create view avaluo30.v_ultima_simulacion_resumen_sne as
select s.simulacion, 
       s.eac,
       s.descripcion,
       s.m_eac,
       s.m_sim, 
       s.m_constr, 
       s.f_terr, 
       s.f_constr, 
       s.count_nof,
       s.avaluo_terreno_vig_nof,
       s.avaluo_construccion_vig_nof,
       s.avaluo_vig_nof,
       s.avaluo_exento_vig_nof,
       s.avaluo_terreno_sim_nof,
       s.avaluo_construccion_sim_nof,
       s.avaluo_sim_nof,
       s.avaluo_exento_sim_nof,
       s.monto_exencion,
       s.tasa,
       s.cnt,
       s.avaluo_terreno_vig,
       s.avaluo_construccion_vig,
       s.avaluo_vig,
       s.avaluo_exento_vig,
       s.cnt_afectos_vigente,
       s.cnt - s.cnt_afectos_vigente as cnt_exentos_vigente,
       s.avaluo_terreno_sim,
       s.avaluo_construccion_sim,
       s.avaluo_sim,
       s.avaluo_exento_sim,
       s.cnt_afectos_simulacion,
       s.cnt - s.cnt_afectos_simulacion as cnt_exentos_simulacion,
       s.cuota_comparacion,
       s.cuota1,
       s.cnt_alza_gradual,
       s.cuota2,
       s.cuota8
  from avaluo30.v_ultima_simulacion_resumen_base_sne s
  join av30_proceso.proceso p
        on p.id = s.id
 order by s.eac, s.simulacion;
