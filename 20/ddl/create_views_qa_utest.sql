use qa;

/* drop views */

drop view if exists qa.v_utest_avaluo cascade;
drop view if exists qa.v_utest_avaluo_exento cascade;
drop view if exists qa.v_utest_coef_depreciacion cascade;
drop view if exists qa.v_utest_coef_superficie cascade;
drop view if exists qa.v_utest_construccion cascade;
drop view if exists qa.v_utest_contribuciones cascade;
drop view if exists qa.v_utest_contribuciones_h cascade;
drop view if exists qa.v_utest_contribuciones_nh cascade;
drop view if exists qa.v_utest_terreno cascade;


/* create views */

create view qa.v_utest_avaluo as
select prb.nombre prueba,
       c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       p.cod_destino,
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
  from (select * from avaluo20.proceso s where binary s.tipo = 'test' order by s.id desc limit 1) s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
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
  left join avaluo20.prueba prb
        on prb.rol = p.rol
 where bc0.id_proceso is null
 order by p.rol;

create view qa.v_utest_avaluo_exento as
select prb.nombre prueba,
       c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       p.cod_destino,
       p.avaluo_total,
       pt.hasta_avaluo exencion_habitacional,
       p.cod_exencion1,
       p.ano_exencion1,
       p.factor_exencion1,
       p.cod_exencion2,
       p.ano_exencion2,
       p.factor_exencion2,
       p.avaluo_exento_comuna,
       p.avaluo_exento_partes,
       p.avaluo_exento_factor,
       p.avaluo_exento_habitacional,
       p.avaluo_exento_total,
       avaluo_exento_calc
  from (select * from avaluo20.proceso s where binary s.tipo = 'test' order by s.id desc limit 1) s
  join avaluo20.proceso_tasa pt
        on pt.id_proceso = s.id
       and pt.es_final = 1 
       and pt.cod_comuna is null
       and pt.cod_destino = 'H'
       and pt.tasa = 0
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
  left join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.prueba prb
        on prb.rol = p.rol
 order by p.rol;

create view qa.v_utest_coef_depreciacion as
select prb.nombre prueba,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       l.num_linea,
       l.ano_construccion,
       cl.cod_clase,
       cl.descripcion,
       l.calidad,
       cl.depreciacion,
       cl.max_depreciacion,
       l.factor_depreciacion
  from (select max(s.id) id from avaluo20.proceso s where binary s.tipo = 'test') s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = p.id_proceso
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  join avaluo20.clase cl
        on cl.id_proceso = l.id_proceso
       and cl.cod_clase = l.cod_clase
  left join avaluo20.calidad ca
        on ca.id_proceso = l.id_proceso
       and ca.cod_clase = l.cod_clase
       and ca.calidad = l.calidad
  left join avaluo20.prueba prb
        on prb.rol = p.rol
 order by p.rol,
       l.num_linea;

create view qa.v_utest_coef_superficie as
select prb.nombre prueba,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       p.rol_padre,
       l.num_linea,
       l.superficie,
       p.superficie_agregada,
       ah.cod_ah,
       ah.superficie_maxima,
       f.superficie_desde,
       f.superficie_hasta,
       f.factor,
       l.factor_superficie
  from (select max(s.id) id from avaluo20.proceso s where binary s.tipo = 'test') s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.linea l
        on l.id_proceso = p.id_proceso
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  join avaluo20.area_homogenea ah
        on ah.id_proceso = p.id_proceso
       and ah.cod_comuna = l.cod_comuna 
       and ah.cod_ah = l.cod_ah
  join avaluo20.factor_superficie f
        on f.id_proceso = p.id_proceso
       and f.cod_comuna = l.cod_comuna
       and f.cod_ah = l.cod_ah
       and f.superficie_desde <= p.superficie_agregada
  left join avaluo20.prueba prb
        on prb.rol = p.rol
 order by p.rol,
       l.num_linea,
       f.superficie_desde;

create view qa.v_utest_construccion as
select prb.nombre prueba,
       c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       p.cod_destino,
       l.eac_base,
       l.num_linea,
       l.superficie,
       l.factor_depreciacion,
       l.factor_guia_comercial,
       l.factor_corrector_comercial,
       l.factor_comunal,
       l.factor_otros,
       l.cod_condicion,
       l.factor_condicion,
       l.cod_clase,
       l.calidad,
       ca.valor_uf,
       s.factor_linea_construccion,
       s.uf,
       s.ipc_desde_creacion,
       l.valor_unitario,
       l.avaluo
  from (select * from avaluo20.proceso s where binary s.tipo = 'test' order by s.id desc limit 1) s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol
       and l.tipo_construccion = 1
  left join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  left join avaluo20.calidad ca
        on ca.id_proceso = s.id
       and ca.cod_clase = l.cod_clase
       and ca.calidad = l.calidad
  left join avaluo20.prueba prb
        on prb.rol = p.rol
 order by p.rol, l.num_linea;

create view qa.v_utest_contribuciones as
select prb.nombre prueba,
       c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.tiene_bien_comun,
       a.eac_base,
       a.cod_destino,
       a.cod_ubicacion,
       case when sne.id_proceso > 0 then 1 else 0 end incl_sobretasa,
       case when n.id_proceso   > 0 then 1 else 0 end excl_sobretasa,
       a.inicio_sobretasa,
       a.fin_sobretasa,
       a.anulacion_sobretasa,
       a.tipo_abandono,
       a.avaluo_total_anterior,
       a.avaluo_total_anterior_ajustado,
       a.avaluo_exento_anterior_calc,
       a.avaluo_exento_anterior_ajustado,
       a.avaluo_exento_anterior_ext,
       a.tipo_avaluo_exento_anterior,
       a.avaluo_total,
       a.avaluo_exento,
       a.tipo_avaluo_exento,
       a.tasa_menor_anterior,
       a.tasa_mayor_anterior,
       min(et.desde_avaluo) avaluo_exento_hab_anterior,
       max(et.desde_avaluo) avaluo_cambio_tasa_anterior,
       e.factor_actualizacion,
       a.tasa_menor,
       a.tasa_mayor,
       min(pt.desde_avaluo) avaluo_exento_hab,
       max(pt.desde_avaluo) avaluo_cambio_tasa,
       s.cuota_base_minima,
       s.ipc_desde_creacion,
       a.cuota_comparacion,
       a.cuota_base,
       a.cuota_sin_benef_alza_gradual sin_alza_gradual,
       ca.cuota_neta1_calc neta1_calc,
       ca.cuota_adicional_calc adicional,
       coalesce(a.hay_sobretasa, '') hay_sobretasa,
       ca.cuota_sobretasa_calc sobretasa,
       ca.cuota_neta_bam neta_bam,
       ca.cuota_adicional_bam adicional_bam,
       ca.cuota_sobretasa_bam sobretasa_bam,
       ca.bam_aplica,
       ca.cuota_neta1 neta1,
       ca.cuota_neta2 neta2,
       ca.cuota1,
       ca.cuota2
  from (select max(s1.id) id from avaluo20.proceso s1 where binary s1.tipo = 'test') sa
  join avaluo20.proceso s
        on s.id = sa.id
  join avaluo20.predio a
        on a.id_proceso = sa.id
       -- and a.cod_comuna = '01201' -- Iquique, por ahora
       -- and a.cod_comuna = '04101' -- La Serena, por ahora
       and a.ano_vigencia_desde < 2022 -- eac.ano
       and a.tipo not in ('BC', 'PA')
  join avaluo20.eac_base e
        on e.eac = s.eac
       and e.eac_base = a.eac_base 
  join avaluo20.contribucion ca
        on ca.id_proceso = s.id
       and ca.rol = a.rol 
  join avaluo20.proceso_tasa pt
        on pt.id_proceso = s.id
       and pt.es_final = 1
       and pt.cod_comuna is null
       and pt.cod_destino = 'H' 
       and pt.tasa > 0
  left join avaluo20.eac_tasa et
        on et.eac = a.eac_base
       and et.cod_comuna is null
       and et.cod_destino = 'H' 
       and et.tasa > 0
  left join avaluo20.comuna c
        on c.cod_comuna = a.cod_comuna
  left join avaluo20.brtmpnosne sne
        on sne.id_proceso = sa.id
       and sne.rol = a.rol_actual
  left join avaluo20.brsimsobretasa n
        on n.id_proceso = sa.id
       and n.rol = a.rol 
  left join avaluo20.prueba prb
        on prb.rol = a.rol
 group by
       prb.nombre,
       c.nombre_comuna,
       substr(a.rol_actual, 6, 5),
       substr(a.rol_actual, 11, 5),
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end,
       a.tiene_bien_comun,
       a.eac_base,
       a.cod_destino,
       a.cod_ubicacion,
       case when sne.id_proceso > 0 then 1 else 0 end,
       case when n.id_proceso   > 0 then 1 else 0 end,
       a.inicio_sobretasa,
       a.fin_sobretasa,
       a.anulacion_sobretasa,
       a.tipo_abandono,
       a.avaluo_total_anterior,
       a.avaluo_total_anterior_ajustado,
       a.avaluo_exento_anterior_calc,
       a.avaluo_exento_anterior_ajustado,
       a.avaluo_exento_anterior_ext,
       a.tipo_avaluo_exento_anterior,
       a.avaluo_total,
       a.avaluo_exento,
       a.tipo_avaluo_exento,
       a.tasa_menor_anterior,
       a.tasa_mayor_anterior,
       e.factor_actualizacion,
       a.tasa_menor,
       a.tasa_mayor,
       s.cuota_base_minima,
       s.ipc_desde_creacion,
       a.cuota_comparacion,
       a.cuota_base,
       a.cuota_sin_benef_alza_gradual,
       ca.cuota_neta1_calc,
       ca.cuota_adicional_calc,
       coalesce(a.hay_sobretasa, ''),
       ca.cuota_sobretasa_calc,
       ca.cuota_neta_bam,
       ca.cuota_adicional_bam,
       ca.cuota_sobretasa_bam,
       ca.bam_aplica,
       ca.cuota_neta1,
       ca.cuota_neta2,
       ca.cuota1,
       ca.cuota2;

create view qa.v_utest_contribuciones_h as
select *
  from qa.v_utest_contribuciones
 where cod_destino = 'H'
 order by rol;

create view qa.v_utest_contribuciones_nh as
select prueba,
       nombre_comuna,
       manzana,
       predio,
       rol,
       tipo,
       tiene_bien_comun,
       eac_base,
       cod_destino,
       cod_ubicacion,
       incl_sobretasa,
       excl_sobretasa,
       inicio_sobretasa,
       fin_sobretasa,
       anulacion_sobretasa,
       tipo_abandono,
       avaluo_total_anterior,
       avaluo_total_anterior_ajustado,
       avaluo_exento_anterior_calc,
       avaluo_exento_anterior_ajustado,
       avaluo_exento_anterior_ext,
       tipo_avaluo_exento_anterior,
       avaluo_total,
       avaluo_exento,
       tipo_avaluo_exento,
       tasa_mayor_anterior tasa_anterior,
       factor_actualizacion,
       tasa_mayor tasa,
       cuota_base_minima,
       ipc_desde_creacion,
       cuota_comparacion,
       cuota_base,
       sin_alza_gradual,
       adicional,
       hay_sobretasa,
       sobretasa,       
       neta1,
       neta2,
       cuota1,
       cuota2
  from qa.v_utest_contribuciones
 where cod_destino <> 'H'
 order by rol;

create view qa.v_utest_terreno as
select prb.nombre prueba,
       c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       p.cod_destino,
       l.eac_base,
       l.num_linea,
       l.superficie,
       l.factor_altura,
       l.cod_excepcion,
       l.factor_excepcion,
       l.factor_frente_fondo,
       l.factor_guia_terreno,
       l.factor_superficie,
       l.factor_corrector_terreno,
       ah.cod_ah,
       ah.valor_uf,
       ah.factor,
       s.factor_linea_terreno,
       s.uf,
       s.ipc_desde_creacion,
       l.valor_unitario,
       l.avaluo
  from (select * from avaluo20.proceso s where binary s.tipo = 'test' order by s.id desc limit 1) s
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2022 -- eac.ano
  join avaluo20.linea l
        on l.id_proceso = s.id
       and l.rol = p.rol
       and l.tipo_terreno = 1
  left join avaluo20.comuna c
        on c.cod_comuna = l.cod_comuna
  left join avaluo20.area_homogenea ah
        on ah.id_proceso = s.id
       and ah.cod_comuna = l.cod_comuna
       and ah.cod_ah = l.cod_ah
  left join avaluo20.prueba prb
        on prb.rol = p.rol
 order by p.rol, l.num_linea;

