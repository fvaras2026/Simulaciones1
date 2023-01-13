use avaluo20;

drop view if exists qa.v_param;

create view qa.v_param as
select p.id,
       p.tipo,
       p.simulacion,
       p.descripcion,
       p.id_catastro,
       p.id_proceso_avaluo,

       p.eac,
       eac.ano,
       eac.moneda moneda_eac,
       p.cuota_base_minima,
       p.factor_linea_terreno,
       p.factor_linea_construccion,
       ebase.factor_avaluo_global,
       p.calcula_avaluo_exento_habitacional exencion_total,
       p.moneda_construccion,
       p.uf,
       p.semestre_uf,
       p.moneda moneda_operacion,
       coalesce(cm.factor_actualizacion, 1) factor_actualizacion,
       t.tasa1,
    
       p.procesa_solo_setup,
       p.procesa_solo_sne,
       p.usa_datos_catastro,
       p.usa_parametros_terreno,
       p.calcula_avaluo_exento_habitacional,
       p.calcula_factor_frente_fondo,
       p.calcula_cuota_comparacion,
       p.ano_depreciacion,

       eb.cnt eac_base,
       sne.cnt sne,
       ah.cnt ah,
       uah.cnt ubicacion_ah,
       gc.cnt grupo_comunal,
       cgc.cnt comuna_grupo,
       pc.cnt piso_comuna,
       cla.cnt clase,
       cal.cnt calidad,
       calin.cnt calidad_linea,
       mcc.cnt mapeo_clase_calidad,
       /*
       dt_cmn.cnt datos_terreno_comuna,
       dt_mnz.cnt datos_terreno_manzana,
       dt_rol.cnt datos_terreno_rol,
       dt_lin.cnt datos_terreno_linea,
       */
       fah.cnt f_ah,
       fal.cnt f_altura,
       -- fag.cnt f_avaluo_global,
       fcm.cnt f_comercial,
       fff.cnt f_frente_fondo,
       fpah.cnt f_predio_ah,
       fsup.cnt f_superficie,
       pt.cnt proceso_tasa
       /*
       st.cnt sobretasa,
       bam.cnt bam
       */
  from proceso p
  join eac
        on eac.eac = p.eac
  left join cambio_moneda cm
        on cm.moneda1 = eac.moneda
       and cm.moneda2 = p.moneda
  left join proceso_tasa_2 t
        on t.id_proceso = p.id
       and t.cod_destino is null
       and t.cod_comuna is null
       and t.es_final = 1
  left join eac_base ebase
        on ebase.id_proceso = p.id
       and ebase.eac_base = p.eac
       and ebase.eac = p.eac 
  left join (select id_proceso, count(*) cnt from area_homogenea group by id_proceso) ah 
        on ah.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  /*
  left join (select id_proceso, count(*) cnt from beneficio_adulto_mayor group by id_proceso) bam
        on bam.id_proceso = p.id
  left join (select id_proceso, count(*) cnt from brsimsobretasa group by id_proceso) st
        on st.id_proceso = p.id
  */
  left join (select id_proceso, count(*) cnt from brtmpnosne group by id_proceso) sne
        on sne.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from calidad group by id_proceso) cal
        on cal.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from calidad_linea group by id_proceso) calin
        on calin.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from clase group by id_proceso) cla
        on cla.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from comuna_grupo_comunal group by id_proceso) cgc
        on cgc.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  /*
  left join (select id_proceso, count(*) cnt from datos_linea_terreno where manzana is null and rol is null group by id_proceso) dt_cmn
        on dt_cmn.id_proceso = p.id
  left join (select id_proceso, count(*) cnt from datos_linea_terreno where manzana is not null and rol is null group by id_proceso) dt_mnz
        on dt_mnz.id_proceso = p.id
  left join (select id_proceso, count(*) cnt from datos_linea_terreno where rol is not null and num_linea is null group by id_proceso) dt_rol
        on dt_rol.id_proceso = p.id
  left join (select id_proceso, count(*) cnt from datos_linea_terreno where rol is not null and num_linea is not null group by id_proceso) dt_lin
        on dt_lin.id_proceso = p.id
  */
  left join (select id_proceso, count(*) cnt from eac_base group by id_proceso) eb
        on eb.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from factor_ah group by id_proceso) fah
        on fah.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from factor_altura group by id_proceso) fal
        on fal.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  -- left join (select id_proceso, count(*) cnt from factor_avaluo_global group by id_proceso) fag
  --       on fag.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from factor_comercial group by id_proceso) fcm
        on fcm.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from factor_frente_fondo group by id_proceso) fff
        on fff.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from factor_predio_ah group by id_proceso) fpah
        on fpah.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from factor_superficie group by id_proceso) fsup
        on fsup.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from grupo_comunal group by id_proceso) gc
        on gc.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from mapeo_clase_calidad group by id_proceso) mcc
        on mcc.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from piso_comuna group by id_proceso) pc
        on pc.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from proceso_tasa group by id_proceso) pt
        on pt.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
  left join (select id_proceso, count(*) cnt from ubicacion_ah group by id_proceso) uah
        on uah.id_proceso = coalesce(p.id_proceso_avaluo, p.id)
 where p.simulacion >= -1
 order by p.id;  
