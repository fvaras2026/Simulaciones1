use qa;

/* drop views */

drop view if exists v_utest_contribuciones cascade;
drop view if exists v_utest_contribuciones_h cascade;
drop view if exists v_utest_contribuciones_nh cascade;


/* create views */

create view qa.v_utest_coef_superficie as
select c.nombre_comuna,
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
 order by p.rol,
       l.num_linea,
       f.superficie_desde;

create view qa.v_utest_contribuciones as
select c.nombre_comuna,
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
       a.eac_base,
       a.cod_destino,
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
       coalesce(a.hay_sobretasa, '') hay_sobretasa,
       a.tasa_menor_anterior,
       a.tasa_mayor_anterior,
       s.avaluo_exento_hab_anterior,
       s.avaluo_cambio_tasa_anterior,
       e.factor_actualizacion,
       a.tasa_menor,
       a.tasa_mayor,
       s.avaluo_exento_hab,
       s.avaluo_cambio_tasa,
       s.cuota_base_minima,
       s.ipc_desde_creacion,
       a.cuota_comparacion,
       a.cuota_base,
       a.cuota_sin_benef_alza_gradual sin_alza_gradual,
       ca.cuota_neta1_calc neta1_calc,
       ca.cuota_adicional_calc adicional,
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
  left join avaluo20.comuna c
        on c.cod_comuna = a.cod_comuna;

create view qa.v_utest_contribuciones_h as
select *
  from qa.v_utest_contribuciones
 where cod_destino = 'H'
 order by rol
 limit 200;

create view qa.v_utest_contribuciones_nh as
select nombre_comuna,
       manzana,
       predio,
       rol,
       tipo,
       eac_base,
       cod_destino,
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
       hay_sobretasa,
       tasa_mayor_anterior tasa_anterior,
       factor_actualizacion,
       tasa_mayor tasa,
       cuota_base_minima,
       ipc_desde_creacion,
       cuota_comparacion,
       cuota_base,
       sin_alza_gradual,
       adicional,
       sobretasa,       
       neta1,
       neta2,
       cuota1,
       cuota2
  from qa.v_utest_contribuciones
 where cod_destino <> 'H'
 order by rol
 limit 200;
