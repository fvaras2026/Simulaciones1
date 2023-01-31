use avaluo20;

drop view if exists v_param_reav_nohab cascade;
drop view if exists v_param_reav_nohab_act cascade;
drop view if exists v_proceso_param cascade;
drop view if exists v_ultima_simulacion cascade;

create view v_ultima_simulacion as
select s.* 
  from avaluo20.proceso s 
  join (select max(id_proceso) id_proceso from ultima_simulacion) u
        on (u.id_proceso is null or s.id <= u.id_proceso)
 where binary s.tipo = 'simulacion' 
 order by s.id desc 
 limit 1;

create view v_variacion as
select id id_proceso,
       simulacion,
       avaluo_vigente,
       avaluo_simulado,
       100 * (avaluo_simulado / avaluo_vigente - 1) var_avaluo,
       cuota_comparacion,
       cuota_sin_alza_gradual,
       100 * (cuota_sin_alza_gradual / cuota_comparacion - 1) var_ag,
       cuota_neta,
       100 * (cuota_neta / cuota_comparacion - 1) var_neta
  from (
select s.id,
       round(s.simulacion) simulacion,
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) avaluo_vigente,
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) avaluo_simulado,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) cuota_sin_alza_gradual,
       sum(c.cuota_neta1) cuota_neta,
       count(*) cnt
  from v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join contribucion c
        on c.id_proceso = s.id
       and c.es_futuro = 0
  join predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       and p.rol = c.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 group by s.id) t
 order by 1;

create view v_proceso_param as
select id,
       id_catastro,
       id_proceso_avaluo,
       tipo,
       simulacion,
       descripcion,
       cuota_base_minima,
       factor_linea_terreno,
       factor_linea_construccion,
       avaluo_no_agricola_exencion_total, -- monto para exencion total, ley 17.235
       moneda_construccion,
       uf,
       semestre_uf,
       moneda,
       procesa_solo_setup,
       procesa_solo_sne,
       usa_datos_catastro,
       usa_parametros_terreno,
       calcula_avaluo_exento_habitacional,
       calcula_factor_frente_fondo,
       calcula_contribuciones,
       calcula_cuota_comparacion,
       ano_depreciacion
  from proceso;

create view v_param_reav_nohab as
select s.id,
       s.eac,
       s.nombre,
       t.tasa,
       s.factor_linea_terreno ajuste_terreno,
       s.factor_linea_construccion ajuste_construccion,
       coalesce(c.moneda1_nombre, nombre_moneda(e.moneda)) moneda_eac,
       coalesce(c.moneda2_nombre, nombre_moneda(s.moneda)) moneda_contribuciones,
       coalesce(c.factor_actualizacion, 1.000000) factor_actualizacion
  from proceso s
  join eac e
        on e.eac = s.eac
  left join proceso_tasa t
        on t.id_proceso = s.id
       and t.es_final = 1
       and t.cod_comuna is null
       and t.cod_destino is null 
       and t.desde_avaluo = 0
       and t.hasta_avaluo is null
  left join cambio_moneda c
        on c.moneda1 = e.moneda
       and c.moneda2 = s.moneda
 order by s.id;
 
create view v_param_reav_nohab_act as
select distinct
       s.id,
       p.eac_base,
       coalesce(c.moneda1_nombre, nombre_moneda(e0.moneda)) moneda_base,
       e.eac,
       eb.factor_avaluo_global,
       coalesce(c.moneda2_nombre, nombre_moneda(e.moneda)) moneda,
       coalesce(c.factor_actualizacion, 1.000000) factor_actualizacion
  from proceso s
  join eac e
        on e.eac = s.eac
  join predio p
        on p.id_proceso = s.id
  join eac e0
        on e0.eac = p.eac_base
  left join eac_base eb
        on eb.id_proceso = s.id
       and eb.eac_base = e0.eac
       and eb.eac = e.eac
  left join cambio_moneda c
        on c.moneda1 = e0.moneda
       and c.moneda2 = e.moneda
 order by 1, 2;