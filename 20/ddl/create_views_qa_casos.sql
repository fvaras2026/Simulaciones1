-- casos para planillas googlesheets

use qa;

/* drop views */

drop view if exists qa.v_casos_avaluo cascade;
drop view if exists qa.v_casos_avaluo_exento cascade;
drop view if exists qa.v_casos_contribuciones cascade;

create view qa.v_casos_avaluo as
select inf.situacion,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.rol_padre,
       p.cod_destino,
       p.cod_ubicacion,
       p.tipo_abandono,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_sne,
       p1.rol rol_bc1,
       bc1.factor_prorrateo prorrateo_bc1,
       p1.avaluo_total avaluo_bc1,
       p2.rol rol_bc2,
       bc2.factor_prorrateo prorrateo_bc2,
       p2.avaluo_total avaluo_bc2,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_global,
       p.factor_avaluo_global,
       p.avaluo_partes,
       p.avaluo_bienes_comunes,
       p.avaluo_total
  from qa.predio_informe inf
  cross join avaluo20.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.rol = inf.rol
  left join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.bien_comun bc1
        on bc1.id_proceso = p.id_proceso
       and bc1.rol_predio = p.rol
  left join avaluo20.predio p1
        on p1.id_proceso = p.id_proceso
       and p1.rol = bc1.rol_bien_comun
       and p1.tipo = 'BC'
  left join avaluo20.bien_comun bc2
        on bc2.id_proceso = p.id_proceso
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join avaluo20.predio p2
        on p2.id_proceso = p.id_proceso
       and p2.rol = bc2.rol_bien_comun
       and p2.tipo = 'BC'
  left join avaluo20.bien_comun bc0
        on bc0.id_proceso = p.id_proceso
       and bc0.rol_predio = p.rol
       and bc0.rol_bien_comun < bc1.rol_bien_comun
 where bc0.id_proceso is null
 order by inf.situacion,
       c.nombre_comuna,
       p.rol;

create view qa.v_casos_avaluo_exento as
select inf.situacion,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.rol_padre,
       p.cod_destino,
       p.avaluo_total,
       s.avaluo_no_agricola_exencion_total,
       p.cod_exencion1,
       p.ano_exencion1,
       p.factor_exencion1,
       p.cod_exencion2,
       p.ano_exencion2,
       p.factor_exencion2, 
       p.avaluo_exento_comuna,
       p.avaluo_exento_partes,
       p.avaluo_exento_factor,
       p.avaluo_exento_total,
       p.avaluo_exento
  from qa.predio_informe inf
  cross join avaluo20.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.rol = inf.rol
  left join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
 order by inf.situacion,
       c.nombre_comuna,
       p.rol;

create view v_casos_contribuciones as
select inf.situacion,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       p.tiene_bien_comun,
       p.eac_base,
       p.cod_destino,
       p.cod_ubicacion,
       case when inc.id_proceso is null then 0 else 1 end as incluido,
       case when exc.id_proceso is null then 0 else 1 end as excluido,
       p.inicio_sobretasa,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_abandono,

       p.avaluo_total_anterior,
       round(p.avaluo_total_anterior * coalesce(cam.factor_actualizacion, 1)) as avaluo_total_anterior_ajustado, -- revisar!
       p.avaluo_exento_anterior,
       round(p.avaluo_exento_anterior * coalesce(cam.factor_actualizacion, 1)) as avaluo_exento_anterior_ajustado, -- revisar!
       c0.tasa1 as tasa_anterior, -- por ahora, tasa 1 (no hay habitacional!)
       c0.cuota_sin_alza_gradual as cuota_sin_alza_gradual_anterior, -- revisar!
       -- pierde sentido al tener las contribuciones en modela actual
       -- round(c0.cuota_sin_alza_gradual * coalesce(cam.factor_actualizacion, 1)) as cuota_sin_alza_gradual_anterior_ajustado, -- revisar!
       
       p.avaluo_total,
       -- round(p.avaluo_total 
       --     * coalesce(cam.factor_actualizacion, 1))
	   --  as avaluo_total_ajustado,
	   c1.avaluo_total as avaluo_total_ajustado,
       p.avaluo_exento,
       -- round(p.avaluo_exento 
       --     * coalesce(cam.factor_actualizacion, 1))
	   --   as avaluo_exento_ajustado,
	   c1.avaluo_exento as avaluo_exento_ajustado,
	   p.tipo_avaluo_exento,
       c1.tasa1 as tasa, -- por ahora, tasa 1 (no hay habitacional!)
       s.cuota_base_minima,
       coalesce(cam.factor_actualizacion, 1) as factor_actualizacion,

       c1.cuota_comparacion,
       c1.cuota_base,
       c1.cuota_sin_alza_gradual,
       c1.cuota_adicional,
       c1.tiene_sobretasa,
       c1.cuota_sobretasa,
       c1.cuota_neta1 neta1,
       c1.cuota_neta2 neta2,
       c1.cuota1,
       c1.cuota2

  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.contribucion c1
        on c1.id_proceso = s.id         
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       and p.rol = c1.rol
  join qa.predio_informe inf
        on inf.rol = p.rol

  /*
  -- ojo, falta incluir tasa 0 para comunas excluidas,
  -- no basta con un or sobre t.cod_comuna, 
  -- porque recuperaria 2 filas...
  -- ademas, esto esta en duro en el query que destino = null,
  -- esto es diferente para reavaluos habitacionales
  join avaluo20.proceso_tasa_2 t
        on t.id_proceso = s.id
       and t.es_final = 1
       and t.cod_comuna is null
       and t.cod_destino is null
  */
  
  join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.brtmpnosne inc
        on inc.id_proceso = p.id_proceso
       and inc.rol = p.rol_actual
  left join avaluo20.brsimsobretasa exc
        on exc.id_proceso = p.id_proceso
       and exc.rol = p.rol 
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = c1.rol          
       
 order by 1, 2, 3, 4
 -- limit 200
;
