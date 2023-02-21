use avaluo30;

drop view if exists avaluo30.v_proceso_param cascade;
drop view if exists avaluo30.v_ultima_simulacion cascade;
drop view if exists avaluo30.v_ultimo_catastro cascade;


create view v_ultima_simulacion as
select s.* 
  from proceso s 
  join (select max(id_proceso) id_proceso from ultima_simulacion) u
        on (u.id_proceso is null or s.id <= u.id_proceso)
 where binary s.tipo = 'simulacion' 
 order by s.id desc 
 limit 1;

create view v_ultimo_catastro as
select s.* 
  from proceso s 
 where binary s.tipo = 'catastro' 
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
       factor_terreno,
       factor_construccion,
       avaluo_exencion_total, -- monto para exencion total, ley 17.235
       tipo_moneda_construccion,
       monto_uf,
       semestre_uf,
       moneda_proceso,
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
