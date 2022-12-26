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