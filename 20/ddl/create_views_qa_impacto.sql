drop view if exists qa.v_avaluo cascade;

create view qa.v_avaluo as
select s.id,
       s.simulacion,
       s.origen,
       count(*) cnt,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(p.avaluo_terreno) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(p.avaluo_construccion) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno)) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion)) av_construccion_ajust                   -- reavaluo construccion ajustado
  from avaluo20.proceso s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < eac.ano
       -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
       and p.num_predio < '70000'
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 group by s.id,
       s.simulacion,
       s.origen;

/*
-- query que genera filas 2 a 9
create view qa.v_impacto1 as
select 10 as version,
       s.id,
       s.simulacion,
       s.origen,
       s.tasa_mayor,
       s.tasa_menor,
       s.factor_linea_terreno,
       s.factor_linea_construccion,
       1 as factor_ajuste_avaluo_global, -- TODO: ver esto!
       s.avaluo_exento_hab,
       s.avaluo_cambio_tasa
  from avaluo20.simulacion_actual sa
  join avaluo.simulacion s
        on s.id = sa.id_proceso_10
 union all
select 20 as version,
       s.id,
       s.simulacion,
       s.origen,
       s.tasa_mayor,
       s.tasa_menor,
       s.factor_linea_terreno,
       s.factor_linea_construccion,
       1 as factor_ajuste_avaluo_global, -- TODO: ver esto!
       s.avaluo_exento_hab,
       s.avaluo_cambio_tasa
  from avaluo20.simulacion_actual sa
  join avaluo20.simulacion s
        on s.id = sa.id_proceso_20;

-- query que genera filas 12 a 14
create view qa.v_impacto2 as
select 10 as version,
       s.id,
       s.simulacion,
       s.origen,
       sum(p.avaluo_total_anterior) avaluo_total_anterior,               -- fila 12, vigente
       sum(p.avaluo_total) avaluo_total,                                 -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) avaluo_terreno_anterior,           -- fila 13, vigente
       sum(p.avaluo_lineas_terreno) avaluo_terreno,                      -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) avaluo_construccion_anterior, -- fila 14, vigente
       sum(p.avaluo_lineas_construccion) avaluo_construccion             -- fila 14, reavaluo
  from avaluo20.simulacion_actual sa
  join avaluo.simulacion s
        on s.id = sa.id_proceso_10
  join avaluo.sim_predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
       -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
       and p.num_predio < '70000'
 group by s.id,
       s.simulacion,
       s.origen
 union all
select 20 as version,
       s.id,
       s.simulacion,
       s.origen,
       sum(p.avaluo_total_anterior) avaluo_total_anterior,               -- fila 12, vigente
       sum(p.avaluo_total) avaluo_total,                                 -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) avaluo_terreno_anterior,           -- fila 13, vigente
       sum(p.avaluo_terreno) avaluo_terreno,                             -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) avaluo_construccion_anterior, -- fila 14, vigente
       sum(p.avaluo_construccion) avaluo_construccion                    -- fila 14, reavaluo
  from avaluo20.simulacion_actual sa
  join avaluo20.simulacion s
        on s.id = sa.id_proceso_20
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
       -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
       and p.num_predio < '70000'
 group by s.id,
       s.simulacion,
       s.origen;

-- query que genera filas 16 y 17
create view qa.v_impacto3 as
select 10 as version,
       s.id,
       s.simulacion,
       s.origen,
       sum(c.cnt_pre_cuota_compara) cuota_comparacion, -- cuota comparacion, columna "vigente" (fila 17)
       sum(c.cnt_pre_neta) cuota_neta_vigente,         -- contribucion neta, columna "vigente" (fila 16)
       sum(c.cont_neta_1_final) cuota_neta_simulada    -- contribucion neta, columna "simulado" (filas 16 y 17)
  from avaluo20.simulacion_actual sa
  join avaluo.simulacion s
        on s.id = sa.id_proceso_10
  join avaluo.sim_predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
       -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
       and p.num_predio < '70000'
  join avaluo.sim_contribuciones2 c
        on c.id_proceso = s.id
       and c.rol = p.rol 
 group by s.id,
       s.simulacion,
       s.origen
 union all
select 20 as version,
       s.id,
       s.simulacion,
       s.origen,
       sum(c.cuota_comparacion) cuota_comparacion,     -- cuota comparacion, columna "vigente" (fila 17)
       sum(c.cuota_neta_anterior) cuota_neta_vigente,  -- contribucion neta, columna "vigente" (fila 16)
       sum(c.cuota_neta1) cuota_neta_simulada          -- contribucion neta, columna "simulado" (filas 16 y 17)
  from avaluo20.simulacion_actual sa
  join avaluo20.simulacion s
        on s.id = sa.id_proceso_20
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
       -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
       and p.num_predio < '70000'
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol 
 group by s.id,
       s.simulacion,
       s.origen;
*/
