use avaluo20;

drop view if exists v_detalle_predios cascade;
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
  from v_ultima_simulacion s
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

create view v_detalle_predios as
select p.id_proceso,
       p.cod_comuna,
       c.nombre_comuna,
       p.cod_ah,
       cast(p.manzana as unsigned) manzana,
       cast(p.num_predio as unsigned) predio,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       cast(substring(p.rol_padre, 11, 5) as unsigned) padre,
       lt.num_linea,
       p.cod_destino,
       d.descripcion destino,
       p.cod_ubicacion,
       p.superficie,
       p.piso_maximo,
       p.anulacion_sobretasa,
       p.tipo_abandono,
       p.fin_periodo,
       ltc.factor_altura factor_altura_ant,
       ltc.cod_excepcion cod_excepcion_ant,
       ltc.factor_excepcion factor_excepcion_ant,
       ltc.factor_frente_fondo factor_frente_fondo_ant,
       ltc.factor_superficie factor_superficie_ant,
       ltc.factor_guia_terreno factor_guia_terreno_ant,
       ltc.factor_corrector_terreno factor_corrector_terreno_ant,
       ltc.factor_terreno_utilizado factor_terreno_utilizado_ant,
       lt.factor_altura,
       lt.cod_excepcion,
       lt.factor_excepcion,
       lt.factor_frente_fondo,
       lt.factor_superficie,
       lt.factor_guia_terreno,
       lt.factor_corrector_terreno,
       lt.factor_terreno_utilizado,
       min(lc.num_linea) num_linea_comercial,
       p.avaluo_terreno_anterior,
       p.avaluo_terreno,
       p.avaluo_construccion_anterior,
       p.avaluo_construccion,
       p.avaluo_global,
       p.avaluo_partes,
       b1.rol bc1_rol,
       b1.avaluo_total bc1_avaluo_total,
       bc1.factor_prorrateo bc1_factor_prorrateo,
       b2.rol bc2_rol,
       b2.avaluo_total bc2_avaluo_total,
       bc2.factor_prorrateo bc2_factor_prorrateo,
       p.avaluo_bienes_comunes,
       p.avaluo_total_anterior,
       p.avaluo_total,
       -- p.avaluo_exento_anterior, -- eliminamos por ahora...
       0 as avaluo_exento_anterior,
       p.avaluo_exento,
       coalesce(cab.factor_actualizacion, 1) as f_vig_rea,
       coalesce(cam.factor_actualizacion, 1) as f_rea_con
  from v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
  join eac
        on eac.eac = s.eac
  join comuna c
        on c.cod_comuna = p.cod_comuna
  join destino d
        on d.cod_destino = p.cod_destino
  left join avaluo20.bien_comun bc1
        on bc1.id_proceso = p.id_proceso
       and bc1.rol_predio = p.rol
  left join avaluo20.predio b1
        on b1.id_proceso = p.id_proceso
       and b1.rol = bc1.rol_bien_comun
       and b1.tipo = 'BC'
  left join avaluo20.bien_comun bc1p
        on bc1p.id_proceso = p.id_proceso
       and bc1p.rol_predio = p.rol
       and bc1p.rol_bien_comun < bc1.rol_bien_comun
  left join avaluo20.bien_comun bc2
        on bc2.id_proceso = p.id_proceso
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join avaluo20.predio b2
        on b2.id_proceso = p.id_proceso
       and b2.rol = bc2.rol_bien_comun
       and b2.tipo = 'BC'
  left join avaluo20.bien_comun bc2p
        on bc2p.id_proceso = p.id_proceso
       and bc2p.rol_predio = p.rol
       and bc2p.rol_bien_comun <> bc1.rol_bien_comun
       and bc2p.rol_bien_comun < bc2.rol_bien_comun
  left join eac eab
        on eab.eac = p.eac_base
  left join cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
       
  left join linea lt
        on lt.id_proceso = p.id_proceso
       and lt.rol = p.rol
       and lt.tipo_terreno = 1

  left join linea ltc
        on ltc.id_proceso = s.id_catastro
       and ltc.rol = p.rol
       and ltc.tipo_terreno = 1
       and ltc.num_linea = lt.num_linea

  left join linea lt0
        on lt0.id_proceso = p.id_proceso
       and lt0.rol = p.rol
       and lt0.tipo_terreno = lt.tipo_terreno
       and lt0.num_linea < lt.num_linea

  left join linea lc
        on lc.id_proceso = p.id_proceso
       and lc.rol = p.rol
       and lc.tipo_construccion = 1
       and (coalesce(lc.factor_guia_comercial, 1) <> 1 or coalesce(lc.factor_corrector_comercial, 1) <> 1)

 where p.ano_vigencia_desde < eac.ano
   and bc1p.rol_bien_comun is null
   and bc2p.rol_bien_comun is null
   and lt0.id_proceso is null
 
 --   and p.id_proceso = 331
 --   and c.nombre_comuna = 'SANTIAGO CENTRO'

group by p.id_proceso,
       p.cod_comuna,
       c.nombre_comuna,
       p.cod_ah,
       cast(p.manzana as unsigned),
       cast(p.num_predio as unsigned),
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end,
       cast(substring(p.rol_padre, 11, 5) as unsigned),
       lt.num_linea,
       p.cod_destino,
       d.descripcion,
       p.cod_ubicacion,
       p.superficie,
       p.piso_maximo,
       p.anulacion_sobretasa,
       p.tipo_abandono,
       p.fin_periodo,
       ltc.factor_altura,
       ltc.cod_excepcion,
       ltc.factor_excepcion,
       ltc.factor_frente_fondo,
       ltc.factor_superficie,
       ltc.factor_guia_terreno,
       ltc.factor_corrector_terreno,
       ltc.factor_terreno_utilizado,
       lt.factor_altura,
       lt.cod_excepcion,
       lt.factor_excepcion,
       lt.factor_frente_fondo,
       lt.factor_superficie,
       lt.factor_guia_terreno,
       lt.factor_corrector_terreno,
       lt.factor_terreno_utilizado,
       p.avaluo_terreno_anterior,
       p.avaluo_terreno,
       p.avaluo_construccion_anterior,
       p.avaluo_construccion,
       p.avaluo_global,
       p.avaluo_partes,
       b1.rol,
       b1.avaluo_total,
       bc1.factor_prorrateo,
       b2.rol,
       b2.avaluo_total,
       bc2.factor_prorrateo,
       p.avaluo_bienes_comunes,
       p.avaluo_total_anterior,
       p.avaluo_total,
       -- p.avaluo_exento_anterior,
       p.avaluo_exento,
       coalesce(cab.factor_actualizacion, 1),
       coalesce(cam.factor_actualizacion, 1)
 -- order by 1, 2, 3, 4
;
