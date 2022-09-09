use avaluo20;

drop view if exists v_predios cascade;
drop view if exists v_predios_sum cascade;

-- simulacion 0 debe ser identica a valores anteriores
create view v_predios as
select s.id id_proceso,
       p.rol,
       p.rol_actual,
       p.rol_padre,
       p.cod_comuna,
       c.nombre_comuna comuna,
       p.num_predio,
       p.eac_base,
       p.tipo,
       p.tiene_bien_comun,
       p.cod_destino,
       p.cod_ubicacion,
       p.superficie,
       p.superficie_agregada,
       p.avaluo_total_anterior av_total_vigente,
       p.avaluo_total av_total,
       p.avaluo_terreno_anterior av_terreno_vigente,
       coalesce(p.avaluo_terreno_partes, p.avaluo_terreno) av_terreno,
       p.avaluo_construccion_anterior av_construccion_vigente,
       coalesce(p.avaluo_construccion_partes, p.avaluo_construccion) av_construccion,
       cam.factor_actualizacion,
       round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total_anterior) av_total_vigente_ajust,               -- avaluo vigente ajustado
       round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_total) av_total_ajust,                                -- reavaluo ajustado
       round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_terreno_anterior) av_terreno_vigente_ajust,           -- avaluo terreno vigente ajustado
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_terreno_partes, p.avaluo_terreno)) av_terreno_ajust, -- reavaluo terreno ajustado
       round(coalesce(cam.factor_actualizacion, 1) * p.avaluo_construccion_anterior) av_construccion_vigente_ajust, -- avaluo construccion vigente ajustado
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(p.avaluo_construccion_partes, p.avaluo_construccion)) av_construccion_ajust -- reavaluo construccion ajustado
  from proceso s
  join eac
        on eac.eac = s.eac
  join predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < eac.ano
       -- and p.tipo not in ('PA', 'BC') -- se reemplaza esta condicion para calzar con Informática
       -- and p.num_predio < '70000' -- se elimina esta condicion, se le deja al usuario
  left join comuna c
        on c.cod_comuna = p.cod_comuna
  left join cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 order by p.rol;

create view v_predios_sum as
select id_proceso, 
       count(*) cnt, 
       sum(av_terreno_vigente_ajust) av_terreno_vig, 
       sum(av_terreno_ajust) av_terreno, 
       sum(av_construccion_vigente_ajust) av_construccion_vig, 
       sum(av_construccion_ajust) av_construccion, 
       sum(av_total_vigente_ajust) av_total_vig, 
       sum(av_total_ajust) av_total 
  from v_predios 
 where num_predio < '70000' 
 group by id_proceso 
 order by 1;