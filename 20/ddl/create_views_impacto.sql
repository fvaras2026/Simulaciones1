use avaluo20;

drop view if exists v_impacto_param cascade;
drop view if exists v_impacto_base_nac cascade;
drop view if exists v_impacto_base_nac_aa cascade;
drop view if exists v_impacto_base_nac_ae cascade;
drop view if exists v_impacto_base_nac_ea cascade;
drop view if exists v_impacto_base_nac_ee cascade;
drop view if exists v_impacto_nac cascade;
drop view if exists v_impacto_nac_aa cascade;
drop view if exists v_impacto_nac_ae cascade;
drop view if exists v_impacto_nac_ea cascade;
drop view if exists v_impacto_nac_ee cascade;
drop view if exists v_impacto_base_cmn cascade;

create view v_impacto_param as
select s.id,
       cast(s.simulacion as decimal(20,0)) simulacion,
       s.origen,
       eac.eac,
       eac.ano ano_eac,
       eac.moneda moneda_avaluo_eac,
       s.cuota_base_minima,
       s.factor_linea_terreno factor_terreno,
       s.factor_linea_construccion factor_construccion,
       s.uf,
       s.semestre_uf,
       s.moneda,
       t.tasa1 tasa
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  left join proceso_tasa_2 t
        on t.id_proceso = s.id
       and t.cod_destino is null
       and t.cod_comuna is null
       and t.es_final = 1;

-- 1. nacional

create view v_impacto_base_nac as
select s.id,
       cast(s.simulacion as decimal(20,0)) simulacion,
       s.origen,
       eac.eac,
       count(*) cnt,
       -- al parecer cuota_anterior no esta cargado...
       sum(case when c.cuota_anterior > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c.cuota1 > 0 then 1 else 0 end) cnt_afectos,
       sum(case when c.cuota_anterior = 0 then 1 else 0 end) cnt_exentos_vigente,
       sum(case when c.cuota1 = 0 then 1 else 0 end) cnt_exentos,
       sum(case when c0.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa_vigente,
       sum(case when c.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa,
       sum(case when c.cuota1_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_1,
       sum(case when c.cuota2_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_2,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno))) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion))) av_construccion_ajust,                  -- reavaluo construccion ajustado
       sum(case when p.avaluo_total_anterior = p.avaluo_total then 1 else 0 end) cnt_mantiene_avaluo, -- avaluo vigente ajustado
       sum(c0.cuota_neta1) contrib_neta1_vigente,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente,
       sum(c0.cuota_neta2) contrib_neta2_vigente,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente,
       sum(c0.cuota_adicional1) cuota_adicional_vigente,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente,
       sum(c0.cuota1) cuota1_vigente,
       avg(c0.cuota1) cuota1_avg_vigente,
       sum(c0.cuota2) cuota2_vigente,
       avg(c0.cuota2) cuota2_avg_vigente,
       sum(p0.superficie) superficie_vigente,

       /* pierde sentido desde que datos de contribuciones ya estan ajustados
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta1)) contrib_neta1_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta1)) contrib_neta1_avg_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta2)) contrib_neta2_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta2)) contrib_neta2_avg_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_adicional)) cuota_adicional_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_sobretasa)) cuota_sobretasa_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota1)) cuota1_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota1)) cuota1_avg_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota2)) cuota2_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota2)) cuota2_avg_vigente_ajust,
       */
       sum(c0.cuota_neta1) contrib_neta1_vigente_ajust,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente_ajust,
       sum(c0.cuota_neta2) contrib_neta2_vigente_ajust,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente_ajust,
       sum(c0.cuota_adicional1) cuota_adicional_vigente_ajust,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente_ajust,
       sum(c0.cuota1) cuota1_vigente_ajust,
       avg(c0.cuota1) cuota1_avg_vigente_ajust,
       sum(c0.cuota2) cuota2_vigente_ajust,
       avg(c0.cuota2) cuota2_avg_vigente_ajust,

       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) contrib_neta_sag,
       sum(c.cuota_neta1) contrib_neta_1,
       avg(c.cuota_neta1) contrib_neta_1_avg,
       sum(case when c.cuota1_concepto = 2 then c0.cuota_neta1 else 0 end) contrib_neta_vigente_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_neta1 else 0 end) contrib_neta_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta1 else 0 end) perdida_por_ag1,
       sum(c.cuota_neta2) contrib_neta_2,
       sum(case when c.cuota2_concepto = 2 then c0.cuota_neta2 else 0 end) contrib_neta_vigente_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_neta2 else 0 end) contrib_neta_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta2 else 0 end) perdida_por_ag2,
       sum(c.cuota_adicional1) cuota_adicional,
       sum(c.cuota_sobretasa1) cuota_sobretasa,
       sum(c.cuota1) cuota_1,
       avg(c.cuota1) cuota_1_avg,
       sum(c.cuota2) cuota_2,
       sum(p.superficie_agregada) superficie,

       sum(case when coalesce(c.alza_gradual1_aplica, 0) = 0 then 1 else 0 end) as cnt_sag,
       sum(case when c0.cuota_neta2 = c.cuota_neta1 then 1 else 0 end) as cnt_mantiene_contrib_neta,
       -- sum(case when c0.cuota_neta2 = c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_mantiene_contrib_neta_sag,
       sum(case when c0.cuota_neta2 = c.cuota_neta1 and c.cuota1_concepto <> 2 then 1 else 0 end) as cnt_mantiene_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1 then 1 else 0 end) as cnt_sube_contrib_neta,
       -- sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1 and c.cuota1_concepto <> 2 then 1 else 0 end) as cnt_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1 then 1 else 0 end) as cnt_baja_contrib_neta,
       -- sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_baja_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1 and c.cuota1_concepto <> 2 then 1 else 0 end) as cnt_baja_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1 then c.cuota_neta1 - c0.cuota_neta2 else 0 end) as monto_sube_contrib_neta,
       -- sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then c.cuota_sin_alza_gradual - c0.cuota_neta2 else 0 end) as monto_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1 and c.cuota1_concepto <> 2 then c.cuota_neta1 - c0.cuota_neta2 else 0 end) as monto_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1 then c0.cuota_neta2 - c.cuota_neta1 else 0 end) as monto_baja_contrib_neta,
       -- sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then c0.cuota_neta2 - c.cuota_sin_alza_gradual else 0 end) as monto_baja_contrib_neta_sag
       sum(case when c0.cuota_neta2 > c.cuota_neta1 and c.cuota1_concepto <> 2 then c0.cuota_neta2 - c.cuota_neta1 else 0 end) as monto_baja_contrib_neta_sag
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       -- and p.ano_vigencia_desde < eac.ano -- vigente (no futuro)
       and p.tipo not in ('PA', 'BC') 
       -- and p.num_predio < '70000' -- esto hace Informatica, en lugar de lo anterior
  join avaluo20.predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 0
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 group by s.id,
       s.simulacion,
       s.origen,
       eac.eac;

create view v_impacto_nac as
select id,
       simulacion,
       origen,
       eac,
       cnt,
       cnt_afectos_vigente,
       cnt_afectos,
       cnt_exentos_vigente,
       cnt_exentos,
       cnt_con_sobretasa_vigente,
       cnt_con_sobretasa,
       cnt_con_alza_gradual_1,
       cnt_con_alza_gradual_2,
       round(cnt_afectos_vigente / cnt * 100, 2) as prc_afectos_vigente,
       round(cnt_afectos         / cnt * 100, 2) as prc_afectos,
       round(cnt_exentos_vigente / cnt * 100, 2) as prc_exentos_vigente,
       round(cnt_exentos         / cnt * 100, 2) as prc_exentos,
       av_total_vigente,              -- fila 12, vigente
       av_total,                      -- fila 12, reavaluo, con error 0.00000015% en prueba
       av_terreno_vigente,            -- fila 13, vigente
       av_terreno,                    -- fila 13, reavaluo
       av_construccion_vigente,       -- fila 14, vigente
       av_construccion,               -- fila 14, reavaluo
       av_total_vigente_ajust,        -- avaluo vigente ajustado
       av_total_ajust,                -- reavaluo ajustado
       av_terreno_vigente_ajust,      -- avaluo terreno vigente ajustado
       av_terreno_ajust,              -- reavaluo terreno ajustado
       av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       av_construccion_ajust,         -- reavaluo construccion ajustado
       cnt_mantiene_avaluo,
       
       contrib_neta1_vigente,
       round(contrib_neta1_avg_vigente) as contrib_neta1_avg_vigente,
       contrib_neta2_vigente,
       round(contrib_neta2_avg_vigente) as contrib_neta2_avg_vigente,
       cuota_adicional_vigente,
       cuota_sobretasa_vigente,
       cuota1_vigente,
       round(cuota1_avg_vigente) as cuota1_avg_vigente,
       cuota2_vigente,
       round(cuota2_avg_vigente) as cuota2_avg_vigente,

       -- pierde sentido desde que datos de contribuciones ya estan ajustados
       contrib_neta1_vigente_ajust,
       round(contrib_neta1_avg_vigente_ajust) as contrib_neta1_avg_vigente_ajust,
       contrib_neta2_vigente_ajust,
       round(contrib_neta2_avg_vigente_ajust) as contrib_neta2_avg_vigente_ajust,
       cuota_adicional_vigente_ajust,
       cuota_sobretasa_vigente_ajust,
       cuota1_vigente_ajust,
       round(cuota1_avg_vigente_ajust) as cuota1_avg_vigente_ajust,
       cuota2_vigente_ajust,
       round(cuota2_avg_vigente_ajust) as cuota2_avg_vigente_ajust,

       cuota_comparacion,
       contrib_neta_sag,
       contrib_neta_1,
       round(contrib_neta_1_avg) as contrib_neta_1_avg,
       contrib_neta_vigente_con_ag1,
       contrib_neta_con_ag1,
       perdida_por_ag1,
       contrib_neta_2,
       contrib_neta_vigente_con_ag2,
       contrib_neta_con_ag2,
       perdida_por_ag2,
       perdida_por_ag1 + perdida_por_ag2 as perdida_por_ag,
       cuota_adicional,
       cuota_sobretasa,
       cuota_1,
       round(cuota_1_avg) as cuota_1_avg,
       cuota_2,

       cnt_sag,
       cnt_mantiene_contrib_neta,
       cnt_mantiene_contrib_neta_sag,
       cnt_sube_contrib_neta,
       cnt_sube_contrib_neta_sag,
       cnt_baja_contrib_neta,
       cnt_baja_contrib_neta_sag,
       monto_sube_contrib_neta,
       monto_sube_contrib_neta_sag,
       monto_baja_contrib_neta,
       monto_baja_contrib_neta_sag,
       
       cuota1_vigente / superficie_vigente as contribucion_superficie_vigente,
       cuota_1 / superficie as contribucion_superficie

  from avaluo20.v_impacto_base_nac;

-- 2. exento a exento

create view v_impacto_base_nac_ee as
select s.id,
       cast(s.simulacion as decimal(20,0)) simulacion,
       s.origen,
       eac.eac,
       count(*) cnt,
       sum(case when c.cuota_anterior > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c.cuota1 > 0 then 1 else 0 end) cnt_afectos,
       sum(case when c.cuota_anterior = 0 then 1 else 0 end) cnt_exentos_vigente,
       sum(case when c.cuota1 = 0 then 1 else 0 end) cnt_exentos,
       sum(case when c0.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa_vigente,
       sum(case when c.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa,
       sum(case when c.cuota1_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_1,
       sum(case when c.cuota2_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_2,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno))) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion))) av_construccion_ajust,                  -- reavaluo construccion ajustado
       sum(case when p.avaluo_total_anterior = p.avaluo_total then 1 else 0 end) cnt_mantiene_avaluo, -- avaluo vigente ajustado
       sum(c0.cuota_neta1) contrib_neta1_vigente,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente,
       sum(c0.cuota_neta2) contrib_neta2_vigente,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente,
       sum(c0.cuota_adicional1) cuota_adicional_vigente,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente,
       sum(c0.cuota1) cuota1_vigente,
       avg(c0.cuota1) cuota1_avg_vigente,
       sum(c0.cuota2) cuota2_vigente,
       avg(c0.cuota2) cuota2_avg_vigente,
       sum(p0.superficie) superficie_vigente,
       sum(c0.cuota_neta1) contrib_neta1_vigente_ajust,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente_ajust,
       sum(c0.cuota_neta2) contrib_neta2_vigente_ajust,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente_ajust,
       sum(c0.cuota_adicional1) cuota_adicional_vigente_ajust,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente_ajust,
       sum(c0.cuota1) cuota1_vigente_ajust,
       avg(c0.cuota1) cuota1_avg_vigente_ajust,
       sum(c0.cuota2) cuota2_vigente_ajust,
       avg(c0.cuota2) cuota2_avg_vigente_ajust,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) contrib_neta_sag,
       sum(c.cuota_neta1) contrib_neta_1,
       avg(c.cuota_neta1) contrib_neta_1_avg,
       sum(case when c.cuota1_concepto = 2 then c0.cuota_neta1 else 0 end) contrib_neta_vigente_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_neta1 else 0 end) contrib_neta_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta1 else 0 end) perdida_por_ag1,
       sum(c.cuota_neta2) contrib_neta_2,
       sum(case when c.cuota2_concepto = 2 then c0.cuota_neta2 else 0 end) contrib_neta_vigente_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_neta2 else 0 end) contrib_neta_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta2 else 0 end) perdida_por_ag2,
       sum(c.cuota_adicional1) cuota_adicional,
       sum(c.cuota_sobretasa1) cuota_sobretasa,
       sum(c.cuota1) cuota_1,
       avg(c.cuota1) cuota_1_avg,
       sum(c.cuota2) cuota_2,
       sum(p.superficie_agregada) superficie,
       sum(case when coalesce(c.alza_gradual1_aplica, 0) = 0   then 1 else 0 end) as cnt_sag,
       sum(case when c0.cuota_neta2 = c.cuota_neta1            then 1 else 0 end) as cnt_mantiene_contrib_neta,
       sum(case when c0.cuota_neta2 = c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_mantiene_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then 1 else 0 end) as cnt_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then 1 else 0 end) as cnt_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_baja_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then c.cuota_neta1            - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then c.cuota_sin_alza_gradual - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then c0.cuota_neta2           - c.cuota_neta1            else 0 end) as monto_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then c0.cuota_neta2           - c.cuota_sin_alza_gradual else 0 end) as monto_baja_contrib_neta_sag
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       -- and p.ano_vigencia_desde < eac.ano -- vigente (no futuro)
       and p.tipo not in ('PA', 'BC') 
       -- and p.num_predio < '70000' -- esto hace Informatica, en lugar de lo anterior
  join avaluo20.predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 0
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 where coalesce(c.cuota_anterior, 0) = 0
   and coalesce(c.cuota1, 0) = 0

 group by s.id,
       s.simulacion,
       s.origen,
       eac.eac;

create view v_impacto_nac_ee as
select id,
       simulacion,
       origen,
       eac,
       cnt,
       cnt_afectos_vigente,
       cnt_afectos,
       cnt_exentos_vigente,
       cnt_exentos,
       cnt_con_sobretasa_vigente,
       cnt_con_sobretasa,
       cnt_con_alza_gradual_1,
       cnt_con_alza_gradual_2,
       round(cnt_afectos_vigente / cnt * 100, 2) as prc_afectos_vigente,
       round(cnt_afectos         / cnt * 100, 2) as prc_afectos,
       round(cnt_exentos_vigente / cnt * 100, 2) as prc_exentos_vigente,
       round(cnt_exentos         / cnt * 100, 2) as prc_exentos,
       av_total_vigente,              -- fila 12, vigente
       av_total,                      -- fila 12, reavaluo, con error 0.00000015% en prueba
       av_terreno_vigente,            -- fila 13, vigente
       av_terreno,                    -- fila 13, reavaluo
       av_construccion_vigente,       -- fila 14, vigente
       av_construccion,               -- fila 14, reavaluo
       av_total_vigente_ajust,        -- avaluo vigente ajustado
       av_total_ajust,                -- reavaluo ajustado
       av_terreno_vigente_ajust,      -- avaluo terreno vigente ajustado
       av_terreno_ajust,              -- reavaluo terreno ajustado
       av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       av_construccion_ajust,         -- reavaluo construccion ajustado
       cnt_mantiene_avaluo,
       
       contrib_neta1_vigente,
       round(contrib_neta1_avg_vigente) as contrib_neta1_avg_vigente,
       contrib_neta2_vigente,
       round(contrib_neta2_avg_vigente) as contrib_neta2_avg_vigente,
       cuota_adicional_vigente,
       cuota_sobretasa_vigente,
       cuota1_vigente,
       round(cuota1_avg_vigente) as cuota1_avg_vigente,
       cuota2_vigente,
       round(cuota2_avg_vigente) as cuota2_avg_vigente,

       -- pierde sentido desde que datos de contribuciones ya estan ajustados
       contrib_neta1_vigente_ajust,
       round(contrib_neta1_avg_vigente_ajust) as contrib_neta1_avg_vigente_ajust,
       contrib_neta2_vigente_ajust,
       round(contrib_neta2_avg_vigente_ajust) as contrib_neta2_avg_vigente_ajust,
       cuota_adicional_vigente_ajust,
       cuota_sobretasa_vigente_ajust,
       cuota1_vigente_ajust,
       round(cuota1_avg_vigente_ajust) as cuota1_avg_vigente_ajust,
       cuota2_vigente_ajust,
       round(cuota2_avg_vigente_ajust) as cuota2_avg_vigente_ajust,

       cuota_comparacion,
       contrib_neta_sag,
       contrib_neta_1,
       round(contrib_neta_1_avg) as contrib_neta_1_avg,
       contrib_neta_vigente_con_ag1,
       contrib_neta_con_ag1,
       perdida_por_ag1,
       contrib_neta_2,
       contrib_neta_vigente_con_ag2,
       contrib_neta_con_ag2,
       perdida_por_ag2,
       perdida_por_ag1 + perdida_por_ag2 as perdida_por_ag,
       cuota_adicional,
       cuota_sobretasa,
       cuota_1,
       round(cuota_1_avg) as cuota_1_avg,
       cuota_2,

       cnt_sag,
       cnt_mantiene_contrib_neta,
       cnt_mantiene_contrib_neta_sag,
       cnt_sube_contrib_neta,
       cnt_sube_contrib_neta_sag,
       cnt_baja_contrib_neta,
       cnt_baja_contrib_neta_sag,
       monto_sube_contrib_neta,
       monto_sube_contrib_neta_sag,
       monto_baja_contrib_neta,
       monto_baja_contrib_neta_sag,
       
       cuota1_vigente / superficie_vigente as contribucion_superficie_vigente,
       cuota_1 / superficie as contribucion_superficie

  from avaluo20.v_impacto_base_nac_ee;

-- 3. exento a afecto:

create view v_impacto_base_nac_ea as
select s.id,
       cast(s.simulacion as decimal(20,0)) simulacion,
       s.origen,
       eac.eac,
       count(*) cnt,
       sum(case when c.cuota_anterior > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c.cuota1 > 0 then 1 else 0 end) cnt_afectos,
       sum(case when c.cuota_anterior = 0 then 1 else 0 end) cnt_exentos_vigente,
       sum(case when c.cuota1 = 0 then 1 else 0 end) cnt_exentos,
       sum(case when c0.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa_vigente,
       sum(case when c.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa,
       sum(case when c.cuota1_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_1,
       sum(case when c.cuota2_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_2,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno))) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion))) av_construccion_ajust,                  -- reavaluo construccion ajustado
       sum(case when p.avaluo_total_anterior = p.avaluo_total then 1 else 0 end) cnt_mantiene_avaluo, -- avaluo vigente ajustado
       sum(c0.cuota_neta1) contrib_neta1_vigente,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente,
       sum(c0.cuota_neta2) contrib_neta2_vigente,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente,
       sum(c0.cuota_adicional1) cuota_adicional_vigente,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente,
       sum(c0.cuota1) cuota1_vigente,
       avg(c0.cuota1) cuota1_avg_vigente,
       sum(c0.cuota2) cuota2_vigente,
       avg(c0.cuota2) cuota2_avg_vigente,
       sum(p0.superficie) superficie_vigente,
       sum(c0.cuota_neta1) contrib_neta1_vigente_ajust,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente_ajust,
       sum(c0.cuota_neta2) contrib_neta2_vigente_ajust,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente_ajust,
       sum(c0.cuota_adicional1) cuota_adicional_vigente_ajust,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente_ajust,
       sum(c0.cuota1) cuota1_vigente_ajust,
       avg(c0.cuota1) cuota1_avg_vigente_ajust,
       sum(c0.cuota2) cuota2_vigente_ajust,
       avg(c0.cuota2) cuota2_avg_vigente_ajust,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) contrib_neta_sag,
       sum(c.cuota_neta1) contrib_neta_1,
       avg(c.cuota_neta1) contrib_neta_1_avg,
       sum(case when c.cuota1_concepto = 2 then c0.cuota_neta1 else 0 end) contrib_neta_vigente_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_neta1 else 0 end) contrib_neta_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta1 else 0 end) perdida_por_ag1,
       sum(c.cuota_neta2) contrib_neta_2,
       sum(case when c.cuota2_concepto = 2 then c0.cuota_neta2 else 0 end) contrib_neta_vigente_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_neta2 else 0 end) contrib_neta_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta2 else 0 end) perdida_por_ag2,
       sum(c.cuota_adicional1) cuota_adicional,
       sum(c.cuota_sobretasa1) cuota_sobretasa,
       sum(c.cuota1) cuota_1,
       avg(c.cuota1) cuota_1_avg,
       sum(c.cuota2) cuota_2,
       sum(p.superficie_agregada) superficie,
       sum(case when coalesce(c.alza_gradual1_aplica, 0) = 0   then 1 else 0 end) as cnt_sag,
       sum(case when c0.cuota_neta2 = c.cuota_neta1            then 1 else 0 end) as cnt_mantiene_contrib_neta,
       sum(case when c0.cuota_neta2 = c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_mantiene_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then 1 else 0 end) as cnt_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then 1 else 0 end) as cnt_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_baja_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then c.cuota_neta1            - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then c.cuota_sin_alza_gradual - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then c0.cuota_neta2           - c.cuota_neta1            else 0 end) as monto_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then c0.cuota_neta2           - c.cuota_sin_alza_gradual else 0 end) as monto_baja_contrib_neta_sag
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       -- and p.ano_vigencia_desde < eac.ano -- vigente (no futuro)
       and p.tipo not in ('PA', 'BC') 
       -- and p.num_predio < '70000' -- esto hace Informatica, en lugar de lo anterior
  join avaluo20.predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 0
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 where coalesce(c.cuota_anterior, 0) = 0
   and coalesce(c.cuota1, 0) > 0

 group by s.id,
       s.simulacion,
       s.origen,
       eac.eac;

create view v_impacto_nac_ea as
select id,
       simulacion,
       origen,
       eac,
       cnt,
       cnt_afectos_vigente,
       cnt_afectos,
       cnt_exentos_vigente,
       cnt_exentos,
       cnt_con_sobretasa_vigente,
       cnt_con_sobretasa,
       cnt_con_alza_gradual_1,
       cnt_con_alza_gradual_2,
       round(cnt_afectos_vigente / cnt * 100, 2) as prc_afectos_vigente,
       round(cnt_afectos         / cnt * 100, 2) as prc_afectos,
       round(cnt_exentos_vigente / cnt * 100, 2) as prc_exentos_vigente,
       round(cnt_exentos         / cnt * 100, 2) as prc_exentos,
       av_total_vigente,              -- fila 12, vigente
       av_total,                      -- fila 12, reavaluo, con error 0.00000015% en prueba
       av_terreno_vigente,            -- fila 13, vigente
       av_terreno,                    -- fila 13, reavaluo
       av_construccion_vigente,       -- fila 14, vigente
       av_construccion,               -- fila 14, reavaluo
       av_total_vigente_ajust,        -- avaluo vigente ajustado
       av_total_ajust,                -- reavaluo ajustado
       av_terreno_vigente_ajust,      -- avaluo terreno vigente ajustado
       av_terreno_ajust,              -- reavaluo terreno ajustado
       av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       av_construccion_ajust,         -- reavaluo construccion ajustado
       cnt_mantiene_avaluo,
       
       contrib_neta1_vigente,
       round(contrib_neta1_avg_vigente) as contrib_neta1_avg_vigente,
       contrib_neta2_vigente,
       round(contrib_neta2_avg_vigente) as contrib_neta2_avg_vigente,
       cuota_adicional_vigente,
       cuota_sobretasa_vigente,
       cuota1_vigente,
       round(cuota1_avg_vigente) as cuota1_avg_vigente,
       cuota2_vigente,
       round(cuota2_avg_vigente) as cuota2_avg_vigente,

       -- pierde sentido desde que datos de contribuciones ya estan ajustados
       contrib_neta1_vigente_ajust,
       round(contrib_neta1_avg_vigente_ajust) as contrib_neta1_avg_vigente_ajust,
       contrib_neta2_vigente_ajust,
       round(contrib_neta2_avg_vigente_ajust) as contrib_neta2_avg_vigente_ajust,
       cuota_adicional_vigente_ajust,
       cuota_sobretasa_vigente_ajust,
       cuota1_vigente_ajust,
       round(cuota1_avg_vigente_ajust) as cuota1_avg_vigente_ajust,
       cuota2_vigente_ajust,
       round(cuota2_avg_vigente_ajust) as cuota2_avg_vigente_ajust,

       cuota_comparacion,
       contrib_neta_sag,
       contrib_neta_1,
       round(contrib_neta_1_avg) as contrib_neta_1_avg,
       contrib_neta_vigente_con_ag1,
       contrib_neta_con_ag1,
       perdida_por_ag1,
       contrib_neta_2,
       contrib_neta_vigente_con_ag2,
       contrib_neta_con_ag2,
       perdida_por_ag2,
       perdida_por_ag1 + perdida_por_ag2 as perdida_por_ag,
       cuota_adicional,
       cuota_sobretasa,
       cuota_1,
       round(cuota_1_avg) as cuota_1_avg,
       cuota_2,

       cnt_sag,
       cnt_mantiene_contrib_neta,
       cnt_mantiene_contrib_neta_sag,
       cnt_sube_contrib_neta,
       cnt_sube_contrib_neta_sag,
       cnt_baja_contrib_neta,
       cnt_baja_contrib_neta_sag,
       monto_sube_contrib_neta,
       monto_sube_contrib_neta_sag,
       monto_baja_contrib_neta,
       monto_baja_contrib_neta_sag,
       
       cuota1_vigente / superficie_vigente as contribucion_superficie_vigente,
       cuota_1 / superficie as contribucion_superficie

  from avaluo20.v_impacto_base_nac_ea;

-- 3. afecto a exento:

create view v_impacto_base_nac_ae as
select s.id,
       cast(s.simulacion as decimal(20,0)) simulacion,
       s.origen,
       eac.eac,
       count(*) cnt,
       sum(case when c.cuota_anterior > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c.cuota1 > 0 then 1 else 0 end) cnt_afectos,
       sum(case when c.cuota_anterior = 0 then 1 else 0 end) cnt_exentos_vigente,
       sum(case when c.cuota1 = 0 then 1 else 0 end) cnt_exentos,
       sum(case when c0.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa_vigente,
       sum(case when c.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa,
       sum(case when c.cuota1_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_1,
       sum(case when c.cuota2_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_2,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno))) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion))) av_construccion_ajust,                  -- reavaluo construccion ajustado
       sum(case when p.avaluo_total_anterior = p.avaluo_total then 1 else 0 end) cnt_mantiene_avaluo, -- avaluo vigente ajustado
       sum(c0.cuota_neta1) contrib_neta1_vigente,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente,
       sum(c0.cuota_neta2) contrib_neta2_vigente,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente,
       sum(c0.cuota_adicional1) cuota_adicional_vigente,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente,
       sum(c0.cuota1) cuota1_vigente,
       avg(c0.cuota1) cuota1_avg_vigente,
       sum(c0.cuota2) cuota2_vigente,
       avg(c0.cuota2) cuota2_avg_vigente,
       sum(p0.superficie) superficie_vigente,
       sum(c0.cuota_neta1) contrib_neta1_vigente_ajust,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente_ajust,
       sum(c0.cuota_neta2) contrib_neta2_vigente_ajust,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente_ajust,
       sum(c0.cuota_adicional1) cuota_adicional_vigente_ajust,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente_ajust,
       sum(c0.cuota1) cuota1_vigente_ajust,
       avg(c0.cuota1) cuota1_avg_vigente_ajust,
       sum(c0.cuota2) cuota2_vigente_ajust,
       avg(c0.cuota2) cuota2_avg_vigente_ajust,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) contrib_neta_sag,
       sum(c.cuota_neta1) contrib_neta_1,
       avg(c.cuota_neta1) contrib_neta_1_avg,
       sum(case when c.cuota1_concepto = 2 then c0.cuota_neta1 else 0 end) contrib_neta_vigente_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_neta1 else 0 end) contrib_neta_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta1 else 0 end) perdida_por_ag1,
       sum(c.cuota_neta2) contrib_neta_2,
       sum(case when c.cuota2_concepto = 2 then c0.cuota_neta2 else 0 end) contrib_neta_vigente_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_neta2 else 0 end) contrib_neta_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta2 else 0 end) perdida_por_ag2,
       sum(c.cuota_adicional1) cuota_adicional,
       sum(c.cuota_sobretasa1) cuota_sobretasa,
       sum(c.cuota1) cuota_1,
       avg(c.cuota1) cuota_1_avg,
       sum(c.cuota2) cuota_2,
       sum(p.superficie_agregada) superficie,
       sum(case when coalesce(c.alza_gradual1_aplica, 0) = 0   then 1 else 0 end) as cnt_sag,
       sum(case when c0.cuota_neta2 = c.cuota_neta1            then 1 else 0 end) as cnt_mantiene_contrib_neta,
       sum(case when c0.cuota_neta2 = c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_mantiene_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then 1 else 0 end) as cnt_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then 1 else 0 end) as cnt_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_baja_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then c.cuota_neta1            - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then c.cuota_sin_alza_gradual - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then c0.cuota_neta2           - c.cuota_neta1            else 0 end) as monto_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then c0.cuota_neta2           - c.cuota_sin_alza_gradual else 0 end) as monto_baja_contrib_neta_sag
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       -- and p.ano_vigencia_desde < eac.ano -- vigente (no futuro)
       and p.tipo not in ('PA', 'BC') 
       -- and p.num_predio < '70000' -- esto hace Informatica, en lugar de lo anterior
  join avaluo20.predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 0
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 where coalesce(c.cuota_anterior, 0) > 0
   and coalesce(c.cuota1, 0) = 0

 group by s.id,
       s.simulacion,
       s.origen,
       eac.eac;

create view v_impacto_nac_ae as
select id,
       simulacion,
       origen,
       eac,
       cnt,
       cnt_afectos_vigente,
       cnt_afectos,
       cnt_exentos_vigente,
       cnt_exentos,
       cnt_con_sobretasa_vigente,
       cnt_con_sobretasa,
       cnt_con_alza_gradual_1,
       cnt_con_alza_gradual_2,
       round(cnt_afectos_vigente / cnt * 100, 2) as prc_afectos_vigente,
       round(cnt_afectos         / cnt * 100, 2) as prc_afectos,
       round(cnt_exentos_vigente / cnt * 100, 2) as prc_exentos_vigente,
       round(cnt_exentos         / cnt * 100, 2) as prc_exentos,
       av_total_vigente,              -- fila 12, vigente
       av_total,                      -- fila 12, reavaluo, con error 0.00000015% en prueba
       av_terreno_vigente,            -- fila 13, vigente
       av_terreno,                    -- fila 13, reavaluo
       av_construccion_vigente,       -- fila 14, vigente
       av_construccion,               -- fila 14, reavaluo
       av_total_vigente_ajust,        -- avaluo vigente ajustado
       av_total_ajust,                -- reavaluo ajustado
       av_terreno_vigente_ajust,      -- avaluo terreno vigente ajustado
       av_terreno_ajust,              -- reavaluo terreno ajustado
       av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       av_construccion_ajust,         -- reavaluo construccion ajustado
       cnt_mantiene_avaluo,
       
       contrib_neta1_vigente,
       round(contrib_neta1_avg_vigente) as contrib_neta1_avg_vigente,
       contrib_neta2_vigente,
       round(contrib_neta2_avg_vigente) as contrib_neta2_avg_vigente,
       cuota_adicional_vigente,
       cuota_sobretasa_vigente,
       cuota1_vigente,
       round(cuota1_avg_vigente) as cuota1_avg_vigente,
       cuota2_vigente,
       round(cuota2_avg_vigente) as cuota2_avg_vigente,

       -- pierde sentido desde que datos de contribuciones ya estan ajustados
       contrib_neta1_vigente_ajust,
       round(contrib_neta1_avg_vigente_ajust) as contrib_neta1_avg_vigente_ajust,
       contrib_neta2_vigente_ajust,
       round(contrib_neta2_avg_vigente_ajust) as contrib_neta2_avg_vigente_ajust,
       cuota_adicional_vigente_ajust,
       cuota_sobretasa_vigente_ajust,
       cuota1_vigente_ajust,
       round(cuota1_avg_vigente_ajust) as cuota1_avg_vigente_ajust,
       cuota2_vigente_ajust,
       round(cuota2_avg_vigente_ajust) as cuota2_avg_vigente_ajust,

       cuota_comparacion,
       contrib_neta_sag,
       contrib_neta_1,
       round(contrib_neta_1_avg) as contrib_neta_1_avg,
       contrib_neta_vigente_con_ag1,
       contrib_neta_con_ag1,
       perdida_por_ag1,
       contrib_neta_2,
       contrib_neta_vigente_con_ag2,
       contrib_neta_con_ag2,
       perdida_por_ag2,
       perdida_por_ag1 + perdida_por_ag2 as perdida_por_ag,
       cuota_adicional,
       cuota_sobretasa,
       cuota_1,
       round(cuota_1_avg) as cuota_1_avg,
       cuota_2,

       cnt_sag,
       cnt_mantiene_contrib_neta,
       cnt_mantiene_contrib_neta_sag,
       cnt_sube_contrib_neta,
       cnt_sube_contrib_neta_sag,
       cnt_baja_contrib_neta,
       cnt_baja_contrib_neta_sag,
       monto_sube_contrib_neta,
       monto_sube_contrib_neta_sag,
       monto_baja_contrib_neta,
       monto_baja_contrib_neta_sag,
       
       cuota1_vigente / superficie_vigente as contribucion_superficie_vigente,
       cuota_1 / superficie as contribucion_superficie

  from avaluo20.v_impacto_base_nac_ae;

-- 4. afecto a afecto:

create view v_impacto_base_nac_aa as
select s.id,
       cast(s.simulacion as decimal(20,0)) simulacion,
       s.origen,
       eac.eac,
       count(*) cnt,
       sum(case when c.cuota_anterior > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c.cuota1 > 0 then 1 else 0 end) cnt_afectos,
       sum(case when c.cuota_anterior = 0 then 1 else 0 end) cnt_exentos_vigente,
       sum(case when c.cuota1 = 0 then 1 else 0 end) cnt_exentos,
       sum(case when c0.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa_vigente,
       sum(case when c.cuota_sobretasa1 > 0 then 1 else 0 end) cnt_con_sobretasa,
       sum(case when c.cuota1_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_1,
       sum(case when c.cuota2_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_2,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno))) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion))) av_construccion_ajust,                  -- reavaluo construccion ajustado
       sum(case when p.avaluo_total_anterior = p.avaluo_total then 1 else 0 end) cnt_mantiene_avaluo, -- avaluo vigente ajustado
       sum(c0.cuota_neta1) contrib_neta1_vigente,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente,
       sum(c0.cuota_neta2) contrib_neta2_vigente,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente,
       sum(c0.cuota_adicional1) cuota_adicional_vigente,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente,
       sum(c0.cuota1) cuota1_vigente,
       avg(c0.cuota1) cuota1_avg_vigente,
       sum(c0.cuota2) cuota2_vigente,
       avg(c0.cuota2) cuota2_avg_vigente,
       sum(p0.superficie) superficie_vigente,
       sum(c0.cuota_neta1) contrib_neta1_vigente_ajust,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente_ajust,
       sum(c0.cuota_neta2) contrib_neta2_vigente_ajust,
       avg(c0.cuota_neta2) contrib_neta2_avg_vigente_ajust,
       sum(c0.cuota_adicional1) cuota_adicional_vigente_ajust,
       sum(c0.cuota_sobretasa1) cuota_sobretasa_vigente_ajust,
       sum(c0.cuota1) cuota1_vigente_ajust,
       avg(c0.cuota1) cuota1_avg_vigente_ajust,
       sum(c0.cuota2) cuota2_vigente_ajust,
       avg(c0.cuota2) cuota2_avg_vigente_ajust,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) contrib_neta_sag,
       sum(c.cuota_neta1) contrib_neta_1,
       avg(c.cuota_neta1) contrib_neta_1_avg,
       sum(case when c.cuota1_concepto = 2 then c0.cuota_neta1 else 0 end) contrib_neta_vigente_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_neta1 else 0 end) contrib_neta_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta1 else 0 end) perdida_por_ag1,
       sum(c.cuota_neta2) contrib_neta_2,
       sum(case when c.cuota2_concepto = 2 then c0.cuota_neta2 else 0 end) contrib_neta_vigente_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_neta2 else 0 end) contrib_neta_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta2 else 0 end) perdida_por_ag2,
       sum(c.cuota_adicional1) cuota_adicional,
       sum(c.cuota_sobretasa1) cuota_sobretasa,
       sum(c.cuota1) cuota_1,
       avg(c.cuota1) cuota_1_avg,
       sum(c.cuota2) cuota_2,
       sum(p.superficie_agregada) superficie,
       sum(case when coalesce(c.alza_gradual1_aplica, 0) = 0   then 1 else 0 end) as cnt_sag,
       sum(case when c0.cuota_neta2 = c.cuota_neta1            then 1 else 0 end) as cnt_mantiene_contrib_neta,
       sum(case when c0.cuota_neta2 = c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_mantiene_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then 1 else 0 end) as cnt_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then 1 else 0 end) as cnt_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then 1 else 0 end) as cnt_baja_contrib_neta_sag,
       sum(case when c0.cuota_neta2 < c.cuota_neta1            then c.cuota_neta1            - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta,
       sum(case when c0.cuota_neta2 < c.cuota_sin_alza_gradual then c.cuota_sin_alza_gradual - c0.cuota_neta2           else 0 end) as monto_sube_contrib_neta_sag,
       sum(case when c0.cuota_neta2 > c.cuota_neta1            then c0.cuota_neta2           - c.cuota_neta1            else 0 end) as monto_baja_contrib_neta,
       sum(case when c0.cuota_neta2 > c.cuota_sin_alza_gradual then c0.cuota_neta2           - c.cuota_sin_alza_gradual else 0 end) as monto_baja_contrib_neta_sag
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       -- and p.ano_vigencia_desde < eac.ano -- vigente (no futuro)
       and p.tipo not in ('PA', 'BC') 
       -- and p.num_predio < '70000' -- esto hace Informatica, en lugar de lo anterior
  join avaluo20.predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
       and c.es_futuro = 0
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 where coalesce(c.cuota_anterior, 0) > 0
   and coalesce(c.cuota1, 0) > 0

 group by s.id,
       s.simulacion,
       s.origen,
       eac.eac;

create view v_impacto_nac_aa as
select id,
       simulacion,
       origen,
       eac,
       cnt,
       cnt_afectos_vigente,
       cnt_afectos,
       cnt_exentos_vigente,
       cnt_exentos,
       cnt_con_sobretasa_vigente,
       cnt_con_sobretasa,
       cnt_con_alza_gradual_1,
       cnt_con_alza_gradual_2,
       round(cnt_afectos_vigente / cnt * 100, 2) as prc_afectos_vigente,
       round(cnt_afectos         / cnt * 100, 2) as prc_afectos,
       round(cnt_exentos_vigente / cnt * 100, 2) as prc_exentos_vigente,
       round(cnt_exentos         / cnt * 100, 2) as prc_exentos,
       av_total_vigente,              -- fila 12, vigente
       av_total,                      -- fila 12, reavaluo, con error 0.00000015% en prueba
       av_terreno_vigente,            -- fila 13, vigente
       av_terreno,                    -- fila 13, reavaluo
       av_construccion_vigente,       -- fila 14, vigente
       av_construccion,               -- fila 14, reavaluo
       av_total_vigente_ajust,        -- avaluo vigente ajustado
       av_total_ajust,                -- reavaluo ajustado
       av_terreno_vigente_ajust,      -- avaluo terreno vigente ajustado
       av_terreno_ajust,              -- reavaluo terreno ajustado
       av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       av_construccion_ajust,         -- reavaluo construccion ajustado
       cnt_mantiene_avaluo,
       
       contrib_neta1_vigente,
       round(contrib_neta1_avg_vigente) as contrib_neta1_avg_vigente,
       contrib_neta2_vigente,
       round(contrib_neta2_avg_vigente) as contrib_neta2_avg_vigente,
       cuota_adicional_vigente,
       cuota_sobretasa_vigente,
       cuota1_vigente,
       round(cuota1_avg_vigente) as cuota1_avg_vigente,
       cuota2_vigente,
       round(cuota2_avg_vigente) as cuota2_avg_vigente,

       -- pierde sentido desde que datos de contribuciones ya estan ajustados
       contrib_neta1_vigente_ajust,
       round(contrib_neta1_avg_vigente_ajust) as contrib_neta1_avg_vigente_ajust,
       contrib_neta2_vigente_ajust,
       round(contrib_neta2_avg_vigente_ajust) as contrib_neta2_avg_vigente_ajust,
       cuota_adicional_vigente_ajust,
       cuota_sobretasa_vigente_ajust,
       cuota1_vigente_ajust,
       round(cuota1_avg_vigente_ajust) as cuota1_avg_vigente_ajust,
       cuota2_vigente_ajust,
       round(cuota2_avg_vigente_ajust) as cuota2_avg_vigente_ajust,

       cuota_comparacion,
       contrib_neta_sag,
       contrib_neta_1,
       round(contrib_neta_1_avg) as contrib_neta_1_avg,
       contrib_neta_vigente_con_ag1,
       contrib_neta_con_ag1,
       perdida_por_ag1,
       contrib_neta_2,
       contrib_neta_vigente_con_ag2,
       contrib_neta_con_ag2,
       perdida_por_ag2,
       perdida_por_ag1 + perdida_por_ag2 as perdida_por_ag,
       cuota_adicional,
       cuota_sobretasa,
       cuota_1,
       round(cuota_1_avg) as cuota_1_avg,
       cuota_2,

       cnt_sag,
       cnt_mantiene_contrib_neta,
       cnt_mantiene_contrib_neta_sag,
       cnt_sube_contrib_neta,
       cnt_sube_contrib_neta_sag,
       cnt_baja_contrib_neta,
       cnt_baja_contrib_neta_sag,
       monto_sube_contrib_neta,
       monto_sube_contrib_neta_sag,
       monto_baja_contrib_neta,
       monto_baja_contrib_neta_sag,
       
       cuota1_vigente / superficie_vigente as contribucion_superficie_vigente,
       cuota_1 / superficie as contribucion_superficie

  from avaluo20.v_impacto_base_nac_aa;

-- informe comunal

create view v_impacto_base_cmn as
select s.id,
       cast(s.simulacion as decimal(20,0)) simulacion,
       s.origen,
       eac.eac,
       cmn.cod_direccion_regional,
       p.cod_comuna,
       cmn.nombre_comuna,
       count(*) cnt,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno))) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion))) av_construccion_ajust                  -- reavaluo construccion ajustado

       /*
       -- al parecer cuota_anterior no esta cargado...
       sum(case when c.cuota_anterior > 0 then 1 else 0 end) cnt_afectos_vigente,
       sum(case when c.cuota1 > 0 then 1 else 0 end) cnt_afectos,
       sum(case when c.cuota_anterior = 0 then 1 else 0 end) cnt_exentos_vigente,
       sum(case when c.cuota1 = 0 then 1 else 0 end) cnt_exentos,
       sum(case when c0.cuota_sobretasa > 0 then 1 else 0 end) cnt_con_sobretasa_vigente,
       sum(case when c.cuota_sobretasa > 0 then 1 else 0 end) cnt_con_sobretasa,
       sum(case when c.cuota1_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_1,
       sum(case when c.cuota2_concepto = 2 then 1 else 0 end) cnt_con_alza_gradual_2,
       sum(p.avaluo_total_anterior) av_total_vigente,               -- fila 12, vigente
       sum(p.avaluo_total) av_total,                                -- fila 12, reavaluo, con error 0.00000015% en prueba
       sum(p.avaluo_terreno_anterior) av_terreno_vigente,           -- fila 13, vigente
       sum(coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno,                            -- fila 13, reavaluo
       sum(p.avaluo_construccion_anterior) av_construccion_vigente, -- fila 14, vigente
       sum(coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion,                  -- fila 14, reavaluo
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior)) av_total_vigente_ajust,               -- avaluo vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total)) av_total_ajust,                                -- reavaluo ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior)) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno))) av_terreno_ajust,                            -- reavaluo terreno ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior)) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       sum(round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion))) av_construccion_ajust,                  -- reavaluo construccion ajustado
       sum(c0.cuota_neta1) contrib_neta1_vigente,
       avg(c0.cuota_neta1) contrib_neta1_avg_vigente,
       sum(c0.cuota_neta1) contrib_neta2_vigente,
       avg(c0.cuota_neta1) contrib_neta2_avg_vigente,
       sum(c0.cuota_adicional) cuota_adicional_vigente,
       sum(c0.cuota_sobretasa) cuota_sobretasa_vigente,
       sum(c0.cuota1) cuota1_vigente,
       avg(c0.cuota1) cuota1_avg_vigente,
       sum(c0.cuota2) cuota2_vigente,
       avg(c0.cuota2) cuota2_avg_vigente,

       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta1)) contrib_neta1_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta1)) contrib_neta1_avg_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta2)) contrib_neta2_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_neta2)) contrib_neta2_avg_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_adicional)) cuota_adicional_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota_sobretasa)) cuota_sobretasa_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota1)) cuota1_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota1)) cuota1_avg_vigente_ajust,
       sum(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota2)) cuota2_vigente_ajust,
       avg(round(coalesce(cam.factor_actualizacion, 1) * c0.cuota2)) cuota2_avg_vigente_ajust,

       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_neta1) contrib_neta_1,
       avg(c.cuota_neta1) contrib_neta_1_avg,
       sum(case when c.cuota1_concepto = 2 then c0.cuota_neta1 else 0 end) contrib_neta_vigente_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_neta1 else 0 end) contrib_neta_con_ag1,
       sum(case when c.cuota1_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta1 else 0 end) perdida_por_ag1,
       sum(c.cuota_neta2) contrib_neta_2,
       sum(case when c.cuota2_concepto = 2 then c0.cuota_neta2 else 0 end) contrib_neta_vigente_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_neta2 else 0 end) contrib_neta_con_ag2,
       sum(case when c.cuota2_concepto = 2 then c.cuota_sin_alza_gradual - c.cuota_neta2 else 0 end) perdida_por_ag2,
       sum(c.cuota_adicional) cuota_adicional,
       sum(c.cuota_sobretasa) cuota_sobretasa,
       sum(c.cuota1) cuota_1,
       avg(c.cuota1) cuota_1_avg,
       sum(c.cuota2) cuota_2
       */
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       and p.ano_vigencia_desde < eac.ano
       and p.tipo not in ('PA', 'BC') 
       -- and p.num_predio < '70000' -- esto hace Informatica, en lugar de lo anterior
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = p.cod_comuna
  -- join avaluo20.direccion_regional dre
  --       on dre.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 group by s.id,
       s.simulacion,
       s.origen,
       eac.eac;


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
