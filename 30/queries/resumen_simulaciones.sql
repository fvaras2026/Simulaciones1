select s.simulacion,
       e.eac_negocio,
       s.descripcion,
       case when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_simulacion,
       case when pp.ano_depreciacion is not null then pp.ano_depreciacion when pp.es_simulacion0 = 1 then eb.ano else e.ano end ano_depreciacion,
       pp.factor_terreno,
       pp.factor_construccion,
       count(*),
       sum(p.avaluo_terreno),
       sum(p.avaluo_construccion),
       sum(p.avaluo),
       sum(round(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1))) avaluo_exento_ajustado,
       sum(a.avaluo_terreno),
       sum(a.avaluo_construccion),
       sum(a.avaluo_bienes_comunes),
       sum(a.avaluo_global),
       sum(a.avaluo),
       sum(ae.avaluo_exento)
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.eac e 
        on e.eac = s.eac
  join av30_proceso.eac eb 
        on eb.eac = e.eac_base
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
       -- and p.cod_comuna = '01101'
  join av30_simulacion.predio ps 
        on ps.id_proceso = s.id_avaluo 
       and ps.rol = p.rol
       and ps.es_futuro = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento ae
        on ae.id_proceso = s.id_avaluo 
       and ae.rol = p.rol
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
	   and ipc.moneda2 = p.moneda_avaluo_exento_dw
 where s.eac = '19'
   and s.simulacion >= 0
 group by 1, 2, 3, 4, 5, 6, 7
 order by s.simulacion;

-- diferencias en avaluo exento
select count(*)
/*
select p.rol,
       p.tipo,
       p.cod_destino,
       p.avaluo,
       a.avaluo,
       p.avaluo_exento_dw,
       round(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1)) avaluo_exento_ajustado,
       e.avaluo_exento,
       p.moneda_avaluo_exento_dw
       */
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
	   and ipc.moneda2 = p.moneda_avaluo_exento_dw
 -- where p.tipo in ('RI', 'RP')
 where abs(p.avaluo - a.avaluo) <= 1000
   and abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) > 1000;

select s.id,
       s.fecha_proceso,
       s.simulacion,
       s.descripcion,
       pp.nombre param_proceso,
       s.id_param_proceso,
       s.id_param_factor_altura,
       s.id_param_factor_construccion,
       s.id_param_factor_frente_fondo,
       s.id_param_valor_construccion,
       pp.ano_depreciacion 
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp on pp.id = s.id_param_proceso
 where s.eac = '19'
   and (s.simulacion >= 0)
 order by 2;
