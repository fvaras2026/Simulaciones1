-- contribuciones:

-- valores globales
select x10.cod_comuna,
       x10.cuota_comparacion,
       x20.cuota_comparacion,
       x10.cuota_neta1,
       x20.cuota_neta1,
       x10.cuota_neta1,
       x20.cuota1,
       x10.cuota2,
       x20.cuota_neta2,
       x10.cuota2,
       x20.cuota2
  from (
select 10 version,
       p.cod_comuna_actual cod_comuna,
       sum(c.cnt_pre_cuota_compara) cuota_comparacion,
       sum(c.cnt_reav_avl_total) avaluo_total,
       sum(c.cnt_reav_avl_exento) avaluo_exento,
       sum(c.cont_sin_benef_alza_gradual) sin_alza_gradual,
       sum(c.cont_adicional) adicional,
       sum(c.cont_sobretasa) sobretasa,
       sum(c.cont_neta_1_final) cuota_neta1,
       sum(convert(c.cont_cuota1_concepto, unsigned)) concepto_cuota1,
       sum(c.cuota1) cuota1,
       sum(c.cont_neta_2) cuota_neta2,
       sum(convert(c.cont_cuota2_concepto, unsigned)) concepto_cuota2,
       sum(c.cuota2) cuota2
  from avaluo.sim_predio p
  join avaluo.sim_contribuciones2 c
        on c.id_proceso = p.id_proceso
       and c.rol = p.rol 
 where p.id_proceso = 101
   and p.cod_comuna_actual in ('01201',   -- Iquique
                               '01211',   -- Alto Hospicio
                               '03201',   -- Copiapo
                               '05301',   -- Valparaiso
                               '14505')   -- Padre Hurtado)
 group by p.cod_comuna_actual) x10
 join (
select 20 version,
       c.cod_comuna,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.avaluo_total) avaluo_total,
       sum(c.avaluo_exento) avaluo_exento,
       sum(c.cuota_sin_benef_alza_gradual) sin_alza_gradual,
       sum(c.cuota_adicional) adicional,
       sum(c.cuota_sobretasa) sobretasa,
       sum(c.cuota_neta1) cuota_neta1,
       sum(convert(c.cuota1_concepto, unsigned)) concepto_cuota1,
       sum(c.cuota1) cuota1,
       sum(c.cuota_neta2) cuota_neta2,
       sum(convert(c.cuota2_concepto, unsigned)) concepto_cuota2,
       sum(c.cuota2) cuota2
  from avaluo20.contribucion c
 where c.id_proceso = 8
 group by c.cod_comuna) x20
    on x20.cod_comuna = x10.cod_comuna
   and (coalesce(x20.cuota_comparacion, -1) != coalesce(x10.cuota_comparacion, -1) or
        coalesce(x20.avaluo_total, -1) != coalesce(x10.avaluo_total, -1) or
        coalesce(x20.avaluo_exento, -1) != coalesce(x10.avaluo_exento, -1) or
        coalesce(x20.sin_alza_gradual, -1) != coalesce(x10.sin_alza_gradual, -1) or
        coalesce(x20.adicional, -1) != coalesce(x10.adicional, -1) or
        coalesce(x20.sobretasa, -1) != coalesce(x10.sobretasa, -1) or
        coalesce(x20.cuota_neta1, -1) != coalesce(x10.cuota_neta1, -1) or
        coalesce(x20.cuota1, -1) != coalesce(x10.cuota1, -1) or
        coalesce(x20.cuota_neta2, -1) != coalesce(x10.cuota_neta2, -1) or
        coalesce(x20.cuota2, -1) != coalesce(x10.cuota2, -1) or
        coalesce(x20.concepto_cuota1, -1) != coalesce(x10.concepto_cuota1, -1) or
        coalesce(x20.concepto_cuota2, -1) != coalesce(x10.concepto_cuota2, -1))
 order by 1;

use avaluo20;
select dr.nombre_direccion_regional,
       count(*),
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(round(c0.cuota_neta1 * 1.071)) cuota_neta1_vigente,
       sum(c.cuota_neta1) cuota_neta1_simulacion,
       sum(coalesce(c.cuota_neta1, 0) - round(coalesce(c0.cuota_neta1, 0) * 1.071)) dif,
       sum(round(c0.cuota1 * 1.071)) cuota1_vigente,
       sum(c.cuota1) cuota1_simulacion,
       sum(round(p0.avaluo_total * 1.071)) avaluo_vigente,
       sum(round(p.avaluo_total * 1.071)) avaluo_simulacion,
       sum(round(p.avaluo_total * 1.071)) - sum(round(p0.avaluo_total * 1.071)) dif_avaluo
  from proceso s
  join predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < 2023
       and p.num_predio < '70000'
  join contribucion c
        on c.id_proceso = p.id_proceso
       and c.rol = p.rol
  left join predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  left join contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  join comuna cmn
        on cmn.cod_comuna = c.cod_comuna
  join direccion_regional dr
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
 where s.id = 331
 group by dr.nombre_direccion_regional
 order by 1;
 
use avaluo20;
select * from proceso;

select rol,
       cuota1_concepto
  from contribucion
 where id_proceso in (331, 332, 333, 334)
   and rol = '011010002200016';
   
select r.nombre_direccion_regional direccion_regional,
       c.nombre_comuna comuna
  from comuna c
  join direccion_regional r
        on r.cod_direccion_regional = c.cod_direccion_regional
 order by 1, 2
  into outfile 'export/comunas.csv' 
fields terminated by ',' 
 lines terminated by '\n';

select distinct
       p.id_proceso,
       p.eac_base,
       e0.moneda,
       e.eac,
       e.moneda,
       c.factor_actualizacion
  from proceso s
  join eac e
        on e.eac = s.eac
  join predio p
        on p.id_proceso = s.id
  join eac e0
        on e0.eac = p.eac_base
  left join cambio_moneda c
        on c.moneda1 = e0.moneda
       and c.moneda2 = e.moneda
 where s.id between 331 and 334
 order by 1, 2;
 
select distinct id_proceso, factor_avaluo_global
  from predio
 where id_proceso between 331 and 334
 order by 1, 2;
 
select * from eac_base
 where eac = '15';
 
select * from cambio_moneda;

use avaluo20;
select * from proceso;

select * from qa.v_contrib;

select * from comuna where nombre_comuna = 'ANTOFAGASTA';

select *
  from contribucion c
 where c.id_proceso in (316, 333)
   and c.cod_comuna = '02201'
   and c.manzana = 819
   and c.num_predio = 1
 order by c.id_proceso;
 
select p.eac_base,
       p.rol,
       p.cod_comuna,
       c.nombre_comuna,
       p.manzana,
       p.num_predio
  from predio p
  join comuna c on c.cod_comuna = p.cod_comuna
 where p.id_proceso = 316
 order by 1, 2
  into outfile 'export/predios_eac_14_15.csv' 
fields terminated by ';' 
 lines terminated by '\n';
; 

select c.id_proceso,
       c.rol,
       c0.cuota_sin_benef_alza_gradual sin_alza_gradual_0,
       c.cuota_comparacion,
       c.cuota_sin_benef_alza_gradual sin_alza_gradual_1,
       c.cuota_base,
       round(c.cuota_base * 1.25) cuota_base_act, 
       c.cuota_neta1_calc,
       c.cuota_neta1,
       c.cuota_neta2_calc,
       c.cuota_neta2,
       c.cuota1
  from contribucion c
  join contribucion c0
        on c0.id_proceso = 316
       and c0.rol = c.rol
       -- and c0.cuota_sin_benef_alza_gradual = 0
       -- and c0.cuota2 = 0
 where c.id_proceso = 333
   and c.cuota_neta1 < c.cuota_sin_benef_alza_gradual - 100000
   -- and c.cuota1 > 0
   ;

insert into qa.predio_informe(situacion, rol)
select 'con alza gradual',
       c.rol
  from contribucion c
  join contribucion c0
        on c0.id_proceso = 316
       and c0.rol = c.rol
       -- and c0.cuota_sin_benef_alza_gradual = 0
       -- and c0.cuota2 = 0
 where c.id_proceso = 333
   and c.cuota_neta1 < c.cuota_sin_benef_alza_gradual - 100000
   -- and c.cuota1 > 0
 limit 10;

commit;

select *
  from qa.v_contrib;
  
select *
  from comuna
 where nombre_comuna = 'CONSTITUCION';
 
select id_proceso,
       rol,
       cuota_neta1
  from contribucion
 where id_proceso in (316, 331)
   and rol = '072080004100017';
   
use avaluo;

select count(*)
  from sim_predio sp
          join simulacion s on s.id = sp.id_simulacion
          join eac on eac.eac = s.eac
          -- join predio_eac pe on pe.eac = s.eac and pe.rol = sp.rol 
          -- join eac_base e on e.eac_base = pe.eac_base
          -- left join exencion e2 on e2.cod_exencion = sp.cod_exencion2
 where sp.id_simulacion = 101
           and sp.ano_vigencia_desde < eac.ano
           and sp.num_predio < '70000';
 
 select count(*)
          from sim_predio sp
          join simulacion s on s.id = sp.id_simulacion
          join eac on eac.eac = s.eac
          join predio_eac pe on pe.eac = s.eac and pe.rol = sp.rol 
          join eac_base e on e.eac_base = pe.eac_base
          left join comuna c on c.cod_comuna = sp.cod_comuna_actual
          left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join destino d on d.cod_destino = sp.cod_destino
          left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
          left join sim_contribuciones2 sc on sc.id_simulacion = sp.id_simulacion and sc.rol = sp.rol 
         where sp.id_simulacion = 101
           and sp.ano_vigencia_desde < eac.ano;
 
 use avaluo;
 
 select * from simulacion;
 
select count(*) from sim_predio where id_simulacion = 101;

select * from comuna where nombre_comuna = 'LA SERENA';

select comuna, manzana, predio, eac from avaluo20_stage.stg_predio_eac where comuna = '04101'
 order by 1, 2, 3
  into outfile 'export/predios_serena.csv' 
fields terminated by ',' 
 lines terminated by '\n';

select comuna, manzana, predio, eac from avaluo20_stage.stg_predio_eac 
 order by 1, 2, 3
  into outfile 'export/predios_nacional.csv' 
fields terminated by ',' 
 lines terminated by '\n';

use avaluo20;
select * from proceso;

update proceso set simulacion = 4, descripcion = 'sin coeficiente frente fondo' where id = 355;

update proceso set calcula_factor_frente_fondo = 0 where id = -1;

commit;

select * from eac_base where id_proceso = 355;

select * from proceso_tasa where id_proceso = 355 and es_final = 1;

select id_proceso, count(*) from predio where id_proceso in (333, 355) group by id_proceso order by 1;

select id_proceso, sum(avaluo_total)
  from predio
 where id_proceso in (333, 355)
 group by id_proceso
 order by 1;
 
-- predios: 130.401
-- avaluo total: 128.176 iguales, 2.225 diferentes
-- avaluo exento: 130.214 iguales, 187 diferentes
select count(*) 
  from predio p0 
  join predio p1 on p1.id_proceso = 355 and p1.rol = p0.rol 
 where p0.id_proceso = 333
   and p1.avaluo_exento <> p0.avaluo_exento
   ;

-- diferencias avaluo total (2.225): 2.209 diferencias terreno, 
--                                      16 diferencias terreno partes

-- 2.214 lineas terreno con diferencia en avaluo
-- 2.081 casos con diferencia en coef excepcion
--    67 casos de diferencia en coef guia terreno
--    66 casos de diferencia en AH, 64 de ellos con diferente valor
--     2 casos con diferencia en coef superficie
select c.nombre_comuna,
       p0.cod_comuna,
       p0.manzana,
       p0.num_predio,
       l0.num_linea,
       -- l0.cod_excepcion,
       -- l1.cod_excepcion,
       -- l0.factor_excepcion,
       -- l1.factor_excepcion
       l0.cod_comuna,
       l1.cod_comuna,
       l0.cod_ah,
       l1.cod_ah,
       -- a0.valor_uf,
       -- a1.valor_uf
       l0.factor_superficie,
       l1.factor_superficie
  from predio p0 
  join comuna c on c.cod_comuna = p0.cod_comuna
  join predio p1 on p1.id_proceso = 355 and p1.rol = p0.rol 
  join linea l0 on l0.id_proceso = p0.id_proceso and l0.rol = p0.rol and l0.tipo_terreno = 1
  join area_homogenea a0 on a0.id_proceso = p0.id_proceso and a0.cod_comuna = l0.cod_comuna and a0.cod_ah = l0.cod_ah
  join linea l1 on l1.id_proceso = p1.id_proceso and l1.rol = l0.rol and l1.tipo_terreno = 1 and l1.num_linea = l0.num_linea
  join area_homogenea a1 on a1.id_proceso = p1.id_proceso and a1.cod_comuna = l1.cod_comuna and a1.cod_ah = l1.cod_ah
 where p0.id_proceso = 333
   -- and c.nombre_comuna >= 'VILLA ALEMANA'
   and p1.avaluo_total <> p0.avaluo_total
   and l1.avaluo <> l0.avaluo
   -- and l1.factor_excepcion <> l0.factor_excepcion
   -- and l1.factor_guia_terreno_ext <> l0.factor_guia_terreno_ext
   -- and a1.valor_uf <> a0.valor_uf
   and l1.factor_superficie <> l0.factor_superficie
 order by 1, 2, 3, 4, 5;

select c.nombre_comuna,
       p0.cod_comuna,
       p0.manzana,
       p0.num_predio,
       p0.avaluo_total,
       p1.avaluo_total
  from predio p0 
  join comuna c on c.cod_comuna = p0.cod_comuna
  join predio p1 on p1.id_proceso = 355 and p1.rol = p0.rol 
 where p0.id_proceso = 333
   and c.nombre_comuna >= 'VALPARAISO'
   and p1.avaluo_total <> p0.avaluo_total
 order by 1, 2, 3, 4;

select count(*)
  from predio p0 
  join comuna c on c.cod_comuna = p0.cod_comuna
  join predio p1 on p1.id_proceso = 355 and p1.rol = p0.rol 
 where p0.id_proceso = 333
   -- and c.nombre_comuna >= 'VILLA ALEMANA'
   and p1.avaluo_total <> p0.avaluo_total;

commit;

-- todos: 130.401
select count(*)
  from predio p
  join avaluo20.proceso s
        on s.id = p.id_proceso
  join avaluo20.eac 
        on eac.eac = s.eac
 where p.id_proceso = 333
   and p.ano_vigencia_desde < eac.ano;

select p.tipo, count(*)
  from predio p
 where p.id_proceso = 333
   -- and p.num_predio < '70000'
 group by p.tipo
 order by 1;

use avaluo20;

select *
  from qa.v_casos_contribuciones;
  
select count(*) from (select distinct rol from prueba) t;
select count(*) from prueba;
select * from prueba;

insert into qa.predio_informe(situacion, rol)
select prb.nombre,
       prb.rol
  from prueba prb
  cross join v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
       and p.rol = prb.rol
  left join qa.predio_informe inf
        on inf.rol = p.rol
 where inf.rol is null;

select * from qa.predio_informe;
select count(*) from qa.predio_informe;
select count(*) from (select distinct rol from qa.predio_informe) t;

use avaluo20;
select * from prueba;
select * from qa.predio_informe;
select * from v_ultima_simulacion;

select avaluo_no_agricola_exencion_total
  from proceso
 where id = 355;
 
select rol,
       tipo,
       avaluo_total,
       avaluo_exento
  from predio
 where id_proceso = 355
   and avaluo_total > 0
   and avaluo_total < 210127
   -- and avaluo_exento < avaluo_total
 order by avaluo_total desc;
 
select *
  from qa.v_casos_contribuciones;

insert into qa.predio_informe(situacion, rol) values('avaluo bajo minimo', '031010100300030');
insert into qa.predio_informe(situacion, rol) values('avaluo bajo minimo', '043040004700023');
insert into qa.predio_informe(situacion, rol) values('avaluo bajo minimo', '114020061100008');
insert into qa.predio_informe(situacion, rol) values('avaluo bajo minimo', '114010104400026');
commit;

select c.nombre_comuna
  from proceso_tasa t
  join comuna c on c.cod_comuna = t.cod_comuna
 where t.id_proceso = -1;
 
select rol,
       cod_exencion1,
       ano_exencion1,
       factor_exencion1,
       cod_exencion2,
       ano_exencion2,
       factor_exencion2
  from predio
 where id_proceso = 355
   and ano_exencion1 > 2022
   and ano_exencion2 > 2022
 order by ano_exencion1;

insert into qa.predio_informe(situacion, rol) values('2 exenciones', '123010032000002');
insert into qa.predio_informe(situacion, rol) values('2 exenciones', '124010005400001');

commit;

select *
  from proceso_export;

select *
  from qa.predio_informe
 where rol in (
'011010935000002',
'011010935000003',
'022010511000006',
'103015510100153');

select count(*)
  from contribucion
 where id_proceso = 355;
 
use avaluo20;
select *
  from proceso;

select id_proceso,
       factor_frente_fondo,
       count(*)
  from predio
 where id_proceso >= 331
 group by id_proceso,
       factor_frente_fondo
 order by 1, 2;

update predio
   set factor_altura = null,
       factor_excepcion = null,
       factor_frente_fondo = null,
       factor_superficie = null,
       factor_comuna_ah = null,
       factor_guia_terreno = null,
       factor_corrector_terreno = null
 where id_proceso >= 331;
 
select id_proceso,
       factor_frente_fondo_calc,
       count(*)
  from linea
 where id_proceso >= 331
   and tipo_terreno = 1
 group by id_proceso,
       factor_frente_fondo_calc
 order by 1, 2;

select *
  from proceso
 where id = 355;
 
select *
  from tarea;
  
select *
  from comuna
 where nombre_comuna = 'ANTOFAGASTA';

select *
  from direccion_regional;
  
select sum(round(p.avaluo_total * 1.071))
  from predio p
  join comuna c 
        on c.cod_comuna = p.cod_comuna
       and c.cod_direccion_regional = '02'
 where p.id_proceso = 331
   and p.num_predio < '70000'
   ;

select sum(round(l.avaluo * 1.071))
  from linea l
  join predio p
        on p.id_proceso = l.id_proceso
       and p.rol = l.rol 
  join comuna c 
        on c.cod_comuna = l.cod_comuna
       and c.cod_direccion_regional = '02'
 where l.id_proceso = 331
   ;

select p.rol,
       p.tipo,
       p.rol_padre,
       padre.tipo tipo_padre
  from predio p
  join predio padre
        on padre.id_proceso = p.id_proceso
       and padre.rol = p.rol_padre
  join comuna c 
        on c.cod_comuna = p.cod_comuna
       and c.cod_direccion_regional = '02'
 where p.id_proceso = 331
   and p.tipo = 'PA';
   
select pbc.rol rol_bc,
       p.rol,
       bc.factor_prorrateo,
       round(pbc.avaluo_total * 1.071) avaluo_bc,
       round(truncate(pbc.avaluo_total * bc.factor_prorrateo, 0) * 1.071) avaluo_asignado,
       round(p.avaluo_bienes_comunes * 1.071) avaluo_bc_calc
  from predio pbc
  join comuna c 
        on c.cod_comuna = pbc.cod_comuna
       and c.cod_direccion_regional = '02'
  join bien_comun bc
        on bc.id_proceso = pbc.id_proceso
       and bc.rol_bien_comun = pbc.rol 
  join predio p
        on p.id_proceso = pbc.id_proceso
       and p.rol = bc.rol_predio
 where pbc.id_proceso = 331
   and pbc.tipo = 'BC'
 order by 1, 2;

select dr.nombre_direccion_regional direccion_regional,
       c.nombre_comuna comuna,
       pbc.rol rol_bc,
       count(*) propiedades_asociadas,
       sum(bc.factor_prorrateo) factor_prorrateo_total
  from predio pbc
  join comuna c 
        on c.cod_comuna = pbc.cod_comuna
  join direccion_regional dr
        on dr.cod_direccion_regional = c.cod_direccion_regional
  join bien_comun bc
        on bc.id_proceso = pbc.id_proceso
       and bc.rol_bien_comun = pbc.rol 
 where pbc.id_proceso = 331
   and pbc.tipo = 'BC'
 group by dr.nombre_direccion_regional,
       c.nombre_comuna,
       pbc.rol
 order by 1, 2, 3
  into outfile 'export/bienes_comunes.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select pre.cod_comuna,
       pre.manzana,
       pre.num_predio,       
       lpad(cast(prc.avaluo_total as char), 15, '0'),
       lpad(cast(prc.avaluo_exento as char), 15, '0'),
       lpad(cast(prc.avaluo_total - prc.avaluo_exento as char), 15, '0'),
       lpad(cast(round(round(prc.avaluo_exento * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            15, '0'),
       lpad(cast(pre.avaluo_total as char), 15, '0'),
       lpad(cast(pre.avaluo_exento as char), 15, '0'),
       lpad(cast(pre.avaluo_total - prc.avaluo_exento as char), 15, '0'),
       lpad(cast(coalesce(cct.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa_0275, 0) as char), 13, '0'),
       lpad(cast(cnt.cuota_comparacion as char), 13, '0'),
       lpad(cast(cnt.cuota_base as char), 13, '0'),
       case when cnt.bam_aplica = 1 then 3 else 1 end, -- falta caso 2 (ficticia)
       lpad(cast(round(round(coalesce(cct.cuota2, 0) * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            13, '0'),
       coalesce(cct.cuota2_concepto, ' '),
       lpad(cast(coalesce(cnt.cuota_neta1, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc),
       lpad(cast(coalesce(cnt.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota2, 0) as char), 13, '0'),
       coalesce(cnt.cuota2_concepto, cnt.cuota2_concepto_calc),
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.cod_ubicacion, ' '),
       lpad(cast(coalesce(pre.ano_exencion, 0) as char), 4, '0'),
       lpad(cast(sco.simulacion as char), 2, '0'),
       case when pre.es_sne = 1 then 'S' else 'N' end,
       case when min(lcc.num_linea) is null then 'N' else 'S' end,
       case when e1.cod_exencion is null and e2.cod_exencion is null then 'N' else 'S' end,
       case when pre.ano_vigencia_desde >= eac.ano then 'S' else 'N' end,
       pre.cod_ah,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       ' ',
       pre.eac_base,
       lpad(coalesce(prc.cod_ah, ''), 6, ' '),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       lpad(coalesce(pre.cod_exencion1, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion1, 0) as char), 4, '0'),
       lpad(coalesce(pre.cod_exencion2, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion2, 0) as char), 4, '0'),
       lpad(coalesce(prc.rut_propietario_num, ''), 8, ' '),
       lpad(coalesce(prc.rut_propietario_dv, ''), 1, ' '),
       pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp
       
  from avaluo20.v_ultima_simulacion sco
  -- from avaluo20.proceso sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.contribucion cct -- contribuciones catastro (vigente)
        on cct.id_proceso = sco.id_catastro
       and cct.rol = pre.rol
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.destino des 
        on des.cod_destino = pre.cod_destino
  left join avaluo20.eac eab
        on eab.eac = pre.eac_base
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sco.moneda
  left join avaluo20.linea lcc
        on lcc.id_proceso = pre.id_proceso
       and lcc.rol = pre.rol
       and lcc.tipo_construccion = 1
       and (coalesce(lcc.factor_guia_comercial, 1) <> 1 or coalesce(lcc.factor_corrector_comercial, 1) <> 1)

  left join exencion e1
        on e1.cod_exencion = pre.cod_exencion1
       and e1.exencion_dfl2 = 1
       and pre.ano_exencion1 >= eac.ano 
  left join exencion e2
        on e2.cod_exencion = pre.cod_exencion2
       and e2.exencion_dfl2 = 1
       and pre.ano_exencion2 >= eac.ano 

 where sco.id = 3340

 group by pre.cod_comuna,
       pre.manzana,
       pre.num_predio,       
       lpad(cast(prc.avaluo_total as char), 15, '0'),
       lpad(cast(prc.avaluo_exento as char), 15, '0'),
       lpad(cast(prc.avaluo_total - prc.avaluo_exento as char), 15, '0'),
       lpad(cast(round(round(prc.avaluo_exento * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            15, '0'),
       lpad(cast(pre.avaluo_total as char), 15, '0'),
       lpad(cast(pre.avaluo_exento as char), 15, '0'),
       lpad(cast(pre.avaluo_total - prc.avaluo_exento as char), 15, '0'),
       lpad(cast(coalesce(cct.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa_0275, 0) as char), 13, '0'),
       lpad(cast(cnt.cuota_comparacion as char), 13, '0'),
       lpad(cast(cnt.cuota_base as char), 13, '0'),
       case when cnt.bam_aplica = 1 then 3 else 1 end, -- falta caso 2 (ficticia)
       lpad(cast(round(round(coalesce(cct.cuota2, 0) * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            13, '0'),
       coalesce(cct.cuota2_concepto, ' '),
       lpad(cast(coalesce(cnt.cuota_neta1, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc),
       lpad(cast(coalesce(cnt.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota2, 0) as char), 13, '0'),
       coalesce(cnt.cuota2_concepto, cnt.cuota2_concepto_calc),
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.cod_ubicacion, ' '),
       lpad(cast(coalesce(pre.ano_exencion, 0) as char), 4, '0'),
       lpad(cast(sco.simulacion as char), 2, '0'),
       case when pre.es_sne = 1 then 'S' else 'N' end,
       case when e1.cod_exencion is null and e2.cod_exencion is null then 'N' else 'S' end,
       case when pre.ano_vigencia_desde >= eac.ano then 'S' else 'N' end,
       pre.cod_ah,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       pre.eac_base,
       lpad(coalesce(prc.cod_ah, ''), 6, ' '),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       lpad(coalesce(pre.cod_exencion1, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion1, 0) as char), 4, '0'),
       lpad(coalesce(pre.cod_exencion2, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion2, 0) as char), 4, '0'),
       lpad(coalesce(prc.rut_propietario_num, ''), 8, ' '),
       lpad(coalesce(prc.rut_propietario_dv, ''), 1, ' '),
       pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp
;

select id, lpad(cast(cast(simulacion as unsigned) as char), 2, '0') simulacion from proceso;

select rol, direccion 
  from predio
 where id_proceso = 316;
 
select rol,
       propietario,
       rut_propietario
  from predio
 where id_proceso = 316;
 
select concat(
           pre.rol,
           pre.cod_comuna,
           pre.manzana,
           pre.num_predio,
           rpad(substr(cmn.nombre_comuna, 1, 40), 40, ' '),
           rpad(substr(prc.propietario, 1, 40), 40, ' '),
           rpad(coalesce(pre.cod_destino, ' '), 2, ' '),
           rpad(substr(dst.descripcion, 1, 25), 25, ' ')
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = pre.cod_comuna
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.destino dst
        on dst.cod_destino = pre.cod_destino
limit 10        
;

select concat(
           pre.rol,
           pre.cod_comuna,
           pre.manzana,
           pre.num_predio,
           rpad(substr(cmn.nombre_comuna, 1, 40), 40, ' '),
           rpad(substr(prc.propietario, 1, 40), 40, ' '),
           rpad(coalesce(pre.cod_destino, ' '), 2, ' '),
           rpad(substr(dst.descripcion, 1, 25), 25, ' '),
           lpad(substr(prc.rut_propietario_num, 1, 9), 9, ' '),
           prc.rut_propietario_dv,
           lpad(cast(pre.avaluo_total as char), 15, '0'),
           '01',                 -- num carta, TODO: ver esto con Tasaciones!!!
           lpad(cast(cnt.cuota_sin_benef_alza_gradual as char), 13, '0'),
           lpad(' ', 25, ' '),   -- tipo camino, TODO: generalizar! (por ahora, blanco para SNE)
           '000',                -- distancia camino, TODO: generalizar! (por ahora, 0 para SNE)
           '0100'                -- ajuste, TODO: ver contenido (que ajuste?) y formato
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = pre.cod_comuna
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.destino dst
        on dst.cod_destino = pre.cod_destino;
        
select rol_predio,
       count(*)
  from bien_comun
 where id_proceso = 355
   and rol_predio in ('012010028300104', '012010028300105', '012110720000022')
 group by rol_predio;

select rol_predio,
       count(*)
  from bien_comun
 where id_proceso = 355
 group by rol_predio
having count(*) > 1;

select rol_predio,
       case when rol_predio = anterior then 2 else 1 end as cnt
  from (
select rol_predio,
       lag(rol_predio, 1, '_') over w as anterior
       -- rol_bien_comun
  from bien_comun
 where id_proceso = 355
   and rol_predio in ('012010028300104', '012010028300105', '012110720000022', '012110720000027')
window w as (order by rol_predio)
 order by 1, 2
 ) t;
 
select row_number() over w as rn,
       lag(rol_padre, 1, '_') over w as rol_padre_anterior,
       rol_padre,
       rol
  from predio p
 where p.id_proceso = 355
   and p.tipo = 'PA'
   and rol_padre in ('023030352300002', '041010096600668', '053030201200001', '082010130000001')
window w as (order by rol_padre)
 order by 1, 2;

select p.rol_padre,
       p.rol,
       count(p0.rol) + 1
  from predio p
  left join predio p0
        on p0.id_proceso = p.id_proceso
       and p0.tipo = 'PA'
       and p0.rol_padre = p.rol_padre
       and p0.rol < p.rol
 where p.id_proceso = 355
   and p.tipo = 'PA'
   and p.rol_padre in ('023030352300002', '041010096600668', '053030201200001', '082010130000001')
 group by p.rol_padre,
       p.rol
 order by 1, 2;
 
select rol_padre,
       count(*)
  from predio p
 where p.id_proceso = 355
   and p.tipo = 'PA'
 group by rol_padre
-- having count(*) > 2
;

use avaluo20;
select concat(
           lin.rol,
           'T',
           lin.num_linea,
           lpad(coalesce(lin.cod_ah, ' '), 6, ' '),
           lpad(cast(truncate(lin.frente * 100) as char), 4, '0')
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.linea lin
        on lin.id_proceso = sav.id
       and lin.tipo_terreno = 1
 order by lin.rol,
       lin.num_linea
;

select     lin.rol,
           'C',
           lin.num_linea,
           rpad(coalesce(lin.cod_clase, ' '), 2, ' ') clase,
           cast(coalesce(lin.calidad, 0) as char) calidad,
           rpad(coalesce(lin.cod_condicion, ' '), 2, ' ') condicion,
           lpad(coalesce(lin.ano_construccion, '0'), 4, '0') ano,
           coalesce(lin.cod_destino, ' ') destino,
           lpad(cast(coalesce(cast(case when coalesce(cld.unidad, 'm2') = 'm2' then lin.superficie else 0 end as unsigned), 0) as char), 7, '0') superficie,
           lpad(cast(coalesce(cast(case when cld.unidad = 'm3' then lin.superficie else 0 end as unsigned), 0) as char), 7, '0') volumen,
           lpad(cast(round(100 * coalesce(lin.factor_condicion, 1)) as char), 3, '0') f_cond,
           lpad(cast(round(1000 * coalesce(lin.factor_depreciacion, 1)) as char), 4, '0') f_depr,
           lpad(cast(coalesce(lin.avaluo, 0) as char), 9, '0') avaluo,
           lpad(cast(coalesce(lin.numero_piso, 0) as char), 3, '0') piso,
           lpad(cast(round(100 * coalesce(lin.factor_otros, 1)) as char), 3, '0') f_otro,
           lpad(cast(round(100 * coalesce(lin.factor_guia_comercial, 1)) as char), 3, '0') f_guic,
           lpad(cast(round(100 * coalesce(lin.factor_corrector_comercial, 1)) as char), 3, '0') f_crrc
                  
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.linea lin
        on lin.id_proceso = sav.id
  left join avaluo20.clase_definicion cld
        on cld.cod_clase = lin.cod_clase
--  where lin.factor_corrector_comercial < 1 -- and lin.factor_guia_comercial > 0
 order by 
       lin.rol,
       lin.num_linea;

select 
           lin.rol,
           'T' tipo,
           lin.num_linea,
           lpad(coalesce(lin.cod_ah, ' '), 6, ' ') ah,
           lpad(cast(round(coalesce(lin.frente, 0) * 100) as char), 6, '0') frente,
           lpad(cast(round(coalesce(lin.factor_guia_terreno, 1) * 100) as char), 4, '0') f_guia,
           lpad(cast(round(coalesce(lin.factor_corrector_terreno, 1) * 100) as char), 4, '0') f_corrector,
           lpad(cast(round(coalesce(lin.superficie, 0) * 100) as char), 12, '0') superficie,
           lpad(cast(coalesce(lin.fondo, 0) as char), 9, '0') fondo,
           lpad(cast(coalesce(lin.avaluo, 0) as char), 9, '0') avaluo,
           lpad(cast(round(coalesce(lin.factor_superficie, 1) * 100) as char), 3, '0') f_superficie,
           lpad(cast(round(coalesce(lin.factor_frente_fondo, 1) * 100) as char), 3, '0') f_frente_fondo,
           lpad(cast(round(coalesce(lin.factor_altura, 1) * 100) as char), 3, '0') f_altura,
           lpad(cast(round(coalesce(lin.factor_excepcion, 1) * 100) as char), 3, '0') f_excepcion
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.linea lin
        on lin.id_proceso = sav.id
 order by lin.superficie desc,
       lin.rol,
       lin.num_linea;

-- 5.723 lineas bc
-- 5.639 copropiedades
select base.rol_predio,
       substr(b1.rol_bien_comun, 6, 10) bc01,
       lpad(cast(round(b1.factor_prorrateo * 1000000) as char), 7, '0') prorrateo1,
       coalesce(substr(b2.rol_bien_comun, 6, 10), '          ') bc02,
       lpad(cast(round(coalesce(b2.factor_prorrateo, 0) * 1000000) as char), 7, '0') prorrateo2
  from (
select bc.id_proceso,
       bc.rol_predio,
       min(bc.rol_bien_comun) bc1,
       max(bc.rol_bien_comun) bc2
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.bien_comun bc
        on bc.id_proceso = sav.id
 group by bc.id_proceso,
       bc.rol_predio) base
  join avaluo20.bien_comun b1
        on b1.id_proceso = base.id_proceso
       and b1.rol_predio = base.rol_predio 
       and b1.rol_bien_comun = base.bc1
  left join avaluo20.bien_comun b2
        on b2.id_proceso = base.id_proceso
       and b2.rol_predio = base.rol_predio 
       and b2.rol_bien_comun = base.bc2
       and base.bc2 > base.bc1
 order by 1, 2, 3, 5;

select rol,
       correl,
       orden_rol,
       glosa,
       cast(ano as char) ano,
       lpad(cast(coalesce(neta, 0) as char), 13, '0') neta,
       lpad(cast(coalesce(sobretasa_0275, 0) as char), 13, '0') sobretasa_0275,
       lpad(cast(coalesce(sobretasa, 0) as char), 13, '0') sobretasa,
       lpad(cast(cuota as char), 13, '0') cuota
  from (
select cnt.rol,
       '001' as correl,
       ' ' as orden_rol,
       'cta 1' as glosa,
       eac.ano,
       cnt.cuota_neta1 neta,
       cnt.cuota_sobretasa_0275 sobretasa_0275,
       cnt.cuota_sobretasa sobretasa,
       cnt.cuota1 cuota
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.contribucion cnt
        on cnt.id_proceso = sav.id
       and cnt.cuota1 > 0
 union
select cnt.rol,
       '002' as correl,
       ' ' as orden_rol,
       'cta 2' as glosa,
       eac.ano as ano,
       cnt.cuota_neta2 as neta,
       cnt.cuota_sobretasa_0275 as sobretasa_0275,
       cnt.cuota_sobretasa as sobretasa,
       cnt.cuota2 as cuota
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.contribucion cnt
        on cnt.id_proceso = sav.id
       and cnt.cuota2 > 0) t
 order by 1, 2;

select *
  from contribucion
 where id_proceso = 356;

    insert into avaluo20.contribucion(
           id_proceso,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           avaluo_total_anterior,
           avaluo_exento_anterior,
           avaluo_afecto_anterior,
           avaluo_exento_anterior_ajustado,
           avaluo_total,
           avaluo_exento,
           avaluo_afecto,
           cuota_neta_anterior,
           cuota_adicional_anterior,
           cuota_sobretasa_anterior,
           cuota_sobretasa_0275_anterior,
           cuota_comparacion_anterior,
           cuota_base_anterior,
           cuota_base_anterior_ind,
           cuota_anterior,
           concepto_giro_anterior,
           cuota_sin_benef_alza_gradual,
           cuota_adicional_calc,
           cuota_sobretasa_ext,
           cuota_sobretasa_0275,
           cuota_neta_bam,
           cuota_neta1_ext,
           cuota_neta2_ext,
           cuota1_concepto,
           cuota2_concepto,
           cuota1_ext,
           cuota2_ext,
           afecto,
           exento)
    select 356,
           c.cnt_eac_origen,
           coalesce(rcc.rol_cnp, c.rol_actual),
           c.comuna_actual,
           c.manzana_actual,
           c.predio_actual,
           c.cnt_pre_avl_total,
           c.cnt_pre_avl_exento,
           c.cnt_pre_avl_afecto,
           c.cnt_pre_avl_exe_ajus,
           c.cnt_reav_avl_total,
           c.cnt_reav_avl_exento,
           c.cnt_reav_avl_afecto,
           c.cnt_pre_neta,
           c.cnt_pre_adic,
           c.cnt_pre_sobretasa,
           c.cnt_pre_st_0275,
           c.cnt_pre_cuota_compara,
           c.cnt_pre_cbase,
           c.cnt_ind_cbase,
           c.cnt_pre_tot_pago,
           c.cnt_pre_concepto,
           coalesce(c.cnt_reav1_tot_sinb, 0),
           c.cnt_reav1_adic,
           c.cnt_reav1_sobretasa,
           c.cnt_reav1_st_0275,
           c.cnt_contrib_bam,
           c.cnt_reav1_neta,
           c.cnt_reav2_neta,
           coalesce(c.cnt_reav1_concepto, c.concepto),
           c.cnt_reav2_concepto,
           c.cnt_reav1_tot_pago,
           c.cnt_reav2_tot_pago,
           c.afecto,
           c.exento
      from avaluo20_stage.stg_contribucion c
      left join avaluo20_stage.stg_contribucion c0
            on c0.rol_actual = c.rol_actual
           and c0.cnt_eac_origen > c.cnt_eac_origen
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.rol_actual = c.rol_actual
     where c.comuna_actual = '01101'
       and c0.rol is null;

select *
  from tarea
 order by id desc;
 
select cod_comuna, count(*)
  from contribucion
 where id_proceso = 356
 group by cod_comuna
 order by 1;

select p.id_proceso, 
       count(*) 
  from predio p 
  join contribucion c on c.id_proceso = p.id_proceso and c.rol = p.rol 
  join brtmpnosne s on s.id_proceso = -1 and s.rol = p.rol
 where p.id_proceso in (316, 356) 
 group by p.id_proceso 
 order by 1;
 
select s.rol,
       c0.cuota1,
       c1.cuota1,
       c0.cuota2,
       c1.cuota2
  from brtmpnosne s
  join contribucion c1
        on c1.id_proceso = 356
       and c1.rol = s.rol
  join predio p1
        on p1.id_proceso = 356
       and p1.rol = s.rol 
  join contribucion c0
        on c0.id_proceso = 316
       and c0.rol = s.rol 
       and c0.cuota1 <> c1.cuota1
 where s.id_proceso = -1;

select *
  from contribucion
 where id_proceso in (316, 356)
   and cod_comuna = '01101'
   and manzana = '00015'
   and num_predio = '00028'
 order by id_proceso;

select * from comuna where cod_comuna = '01101'; 
select id, tipo, simulacion, descripcion from proceso order by 1; 

select id, tipo, simulacion, descripcion, 
       procesa_solo_sne,
       calcula_avaluo_exento_habitacional,
       calcula_factor_frente_fondo,
       calcula_cuota_comparacion
  from proceso
 order by id;

select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       lpad(pre.eac_base, 2, '0') eac,
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(pre.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(pre.cod_ubicacion, ' '),
       coalesce(pre.avaluo_total, 0) avaluo_total,
       coalesce(pre.avaluo_exento, 0) avaluo_exento,
       case tipo_avaluo_exento when ''      then 0
                               when 'FCTR1' then 1
                               when 'FCTR2' then 2
                               else              3
       end,
       coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno, 0) avaluo_terreno,
       coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion, 0) avaluo_construccion,
       coalesce(pre.cod_exencion1, '0'),
       coalesce(pre.cod_exencion2, '0'),
       coalesce(pre.ano_exencion1, 0),
       coalesce(pre.ano_exencion2, 0),
       coalesce(cgc.cod_grupo_comunal, '0'),
       coalesce(pre.otro, ' '),

       case when pre.tipo = 'BC' then 'S' else 'N' end,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       pre.eac_base,
       pre.rol_padre,

       '---' marca_municipal
       
  from avaluo20.v_ultima_simulacion s
  -- from avaluo20.proceso s
  join avaluo20.eac 
        on eac.eac = s.eac
  join avaluo20.predio pre -- predio anterior (catastro)
        on pre.id_proceso = s.id_catastro
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.comuna_grupo_comunal cgc
        on cgc.id_proceso = pre.id_proceso
       and cgc.cod_comuna = pre.cod_comuna
  left join avaluo20.destino des 
        on des.cod_destino = pre.cod_destino
  left join avaluo20.eac eab
        on eab.eac = pre.eac_base
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 limit 20;

use avaluo20;
select *
  from tarea
 order by id desc;
 
    update predio p
      join (
    select bc.rol_bien_comun,
           count(*) cnt
	  from bien_comun bc
     where bc.id_proceso = 4000
     group by bc.rol_bien_comun) b
            on b.rol_bien_comun = p.rol_bc_1
       set p.unidades_bc_1 = b.cnt
     where p.id_proceso = 4000
       and p.cod_comuna = '0'
       and p.rol_bc_1 is not null;

select pre.rol,
       pre.tipo,
       pre.tiene_bien_comun,
       pre.rol_bc_1,
       pre.rol_bc_2,
       coalesce(pre.num_partes, 0) num_partes,
       coalesce(pre.unidades_bc_1, 0) unidades_bc1,
       coalesce(pre.unidades_bc_2, 0) unidades_bc2
  from avaluo20.v_ultima_simulacion s
  join avaluo20.predio pre -- predio anterior (catastro)
        on pre.id_proceso = s.id_catastro
 where pre.rol_bc_2 is not null
 limit 100
;

select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac',
       'tipo_linea',
       'num_linea',
       'avaluo',
       'clase_construccion',
       'calidad_construccion',
       'ano_construccion',
       'superficie_volumen',
       'piso',
       'coef_guia_comercial',
       'coef_corrector_comercial',
       'coef_otro',
       'coef_depreciacion',
       'destino',
       'condicion_especial',
       'estado_conservacion',
       'superficie_terreno',
       'tipo_linea_terreno', -- S/T
       'cod_sector_comunal',
       'cod_exencion',
       'cod_suelo_agricola',
       'coef_guia',
       'coef_corrector',
       'frente',
       'fondo',
       'ind_geometria',
       'coef_uso_exclusivo',
       'area_homogenea',
       'coef_superficie',
       'coef_frente_fondo',
       'coef_altura',
       'coef_factor_excepcional',
       'cod_factor_excepcional'

 union all

select *
  from (
select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       coalesce(pre.eac_base, ' ') eac,
       case when lin.tipo_terreno = 1 then 'T'
            when lin.tipo_construccion = 1 then 'C'
            else ' '
       end tipo_linea,
       lin.num_linea,
       coalesce(lin.avaluo, 0) avaluo,
       coalesce(lin.cod_clase, ' ') clase,
       coalesce(lin.calidad, 0) calidad,
       coalesce(lin.ano_construccion, 0) ano_construccion,
       case when lin.tipo_construccion = 1 then coalesce(lin.superficie, 0) else 0 end superficie_construccion, -- TODO: revisar!
       coalesce(lin.numero_piso, 0) pisos,
       
       coalesce(lin.factor_guia_comercial, 1.00) coef_guia_comercial,
       coalesce(lin.factor_corrector_comercial, 1.00) coef_corrector_comercial,
       coalesce(lin.factor_otros, 1.00) coef_otros,
       coalesce(lin.factor_depreciacion, 1.000) coef_depreciacion,
       coalesce(lin.cod_destino, ' ') destino,
       coalesce(lin.cod_condicion, ' ') condicion_especial,
       ' ' estado_conservacion, -- TODO: revisar!
       case when lin.tipo_terreno = 1 then coalesce(lin.superficie, 0) else 0 end superficie_terreno, -- TODO: revisar!
       
       'S' tipo_linea_terreno, -- TODO: revisar!
       0 cod_sector_comunal, -- TODO: revisar!
       0 cod_exencion, -- TODO: revisar!
       ' ' cod_suelo_agricola, -- TODO: revisar!
       coalesce(lin.factor_guia_terreno, 1.00) coef_guia_terreno,
       coalesce(lin.factor_corrector_terreno, 1.00) coef_corrector_terreno,
       coalesce(lin.frente, 0.00) frente,
       coalesce(lin.fondo, 0) fondo,
       ' ' ind_geometria, -- TODO: revisar!
       0.00 coef_uso_exclusivo, -- TODO: revisar!
       coalesce(lin.cod_ah, ' ') area_homogenea,
       coalesce(lin.factor_superficie, 1.00) coef_superficie,
       coalesce(lin.factor_frente_fondo, 1.00) coef_frente_fondo,
       coalesce(lin.factor_altura, 1.00) coef_altura,
       coalesce(lin.factor_excepcion, 1.00) coef_excepcion,
       coalesce(lin.cod_excepcion, ' ') cod_excepcion

order by 1, 2, 3, 5, 6
       ) t;
       
select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       coalesce(pre.eac_base, ' ') eac,
       coalesce(pre.cod_destino, ' ') destino,
       coalesce(pre.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(pre.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(pre.cod_ubicacion, ' ') ubicacion,
       coalesce(pre.avaluo_total, 0) avaluo_total,
       coalesce(pre.avaluo_exento, 0) avaluo_exento,
       case pre.tipo_avaluo_exento when ''      then 0
                               when 'FCTR1' then 1
                               when 'FCTR2' then 2
                               else              3
       end tipo_exencion,
       coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno, 0) avaluo_terreno,
       coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion, 0) avaluo_construccion,
       coalesce(pre.cod_exencion1, '0') cod_exencion1,
       coalesce(pre.cod_exencion2, '0') cod_exencion2,
       coalesce(pre.ano_exencion1, 0) ano_exencion1,
       coalesce(pre.ano_exencion2, 0) ano_exencion2,
       coalesce(cgc.cod_grupo_comunal, '0') grupo_comunal,
       coalesce(pre.otro, ' ') otro,
       case when pre.tipo = 'BC' then 'S' else 'N' end es_bien_comun,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when pre.tipo = 'RP' then 'S' else 'N' end es_padre,
       coalesce(pre.eac_base, ' ') eac_base,
       coalesce(substr(pre.rol_padre, 1, 5), '0') comuna_padre,
       coalesce(substr(pre.rol_padre, 6, 5), '0') manzana_padre,
       coalesce(substr(pre.rol_padre, 11, 5), '0') predio_padre,
       coalesce(pre.num_partes, 0) num_partes,
       coalesce(pre.unidades_bc_1, 0) unidades_bc1,
       coalesce(pre.unidades_bc_2, 0) unidades_bc2,
       coalesce(pre.anulacion_sobretasa, ' ') anulacion_sobretasa,
       coalesce(pre.avaluo_global, 0) avaluo_global,
       coalesce(pre.avaluo_global, 0) avaluo_global_anterior,
       coalesce(pre.cod_ah, ' ') ah,
       coalesce(pre.tipo_abandono, ' ') tipo_abandono,
       coalesce(pre.inicio_sobretasa, 0) inicio_sobretasa,
       coalesce(pre.fin_periodo, 0) fin_sobretasa,
       coalesce(pre.factor_exencion1 * 100, 0) factor_exencion1,
       coalesce(pre.factor_exencion2 * 100, 0) factor_exencion2,
       coalesce(pre.piso_maximo, 0) piso,
       '---' marca_municipal
       
  from avaluo20.v_ultima_simulacion s
  join avaluo20.predio pre -- predio anterior (catastro)
        on pre.id_proceso = s.id_catastro
  left join avaluo20.comuna_grupo_comunal cgc
        on cgc.id_proceso = pre.id_proceso
       and cgc.cod_comuna = pre.cod_comuna
 order by 1, 2, 3

 -- where sco.id = 334
 limit 20
;

select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       coalesce(pre.eac_base, ' ') eac,
       case when lin.tipo_terreno = 1 then 'T'
            when lin.tipo_construccion = 1 then 'C'
            else ' '
       end tipo_linea,
       lin.num_linea,
       coalesce(lin.avaluo, 0) avaluo,
       coalesce(lin.cod_clase, ' ') clase,
       coalesce(lin.calidad, 0) calidad,
       coalesce(lin.ano_construccion, 0) ano_construccion,
       case when lin.tipo_construccion = 1 then coalesce(lin.superficie, 0.00) else 0.00 end superficie_construccion, -- TODO: revisar!
       coalesce(lin.numero_piso, 0) pisos,
       
       coalesce(lin.factor_guia_comercial, 1.00) coef_guia_comercial,
       coalesce(lin.factor_corrector_comercial, 1.00) coef_corrector_comercial,
       coalesce(lin.factor_otros, 1.00) coef_otros,
       coalesce(lin.factor_depreciacion, 1.000) coef_depreciacion,
       coalesce(lin.cod_destino, ' ') destino,
       coalesce(lin.cod_condicion, ' ') condicion_especial,
       ' ' estado_conservacion, -- TODO: revisar!
       case when lin.tipo_terreno = 1 then coalesce(lin.superficie, 0.00) else 0.00 end superficie_terreno, -- TODO: revisar!
       
       'S' tipo_linea_terreno, -- TODO: revisar!
       0 cod_sector_comunal, -- TODO: revisar!
       0 cod_exencion, -- TODO: revisar!
       ' ' cod_suelo_agricola, -- TODO: revisar!
       coalesce(lin.factor_guia_terreno, 1.00) coef_guia_terreno,
       coalesce(lin.factor_corrector_terreno, 1.00) coef_corrector_terreno,
       coalesce(lin.frente, 0.00) frente,
       coalesce(lin.fondo, 0) fondo,
       ' ' ind_geometria, -- TODO: revisar!
       0.00 coef_uso_exclusivo, -- TODO: revisar!
       coalesce(lin.cod_ah, ' ') area_homogenea,
       coalesce(lin.factor_superficie, 1.00) coef_superficie,
       coalesce(lin.factor_frente_fondo, 1.00) coef_frente_fondo,
       coalesce(lin.factor_altura, 1.00) coef_altura,
       coalesce(lin.factor_excepcion, 1.00) coef_excepcion,
       coalesce(lin.cod_excepcion, ' ') cod_excepcion

  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac 
        on eac.eac = s.eac
  join avaluo20.predio pre -- predio anterior (catastro)
        on pre.id_proceso = s.id_catastro
  join avaluo20.linea lin
        on lin.id_proceso = pre.id_proceso
       and lin.rol = pre.rol

-- order by 1, 2, 3, 5, 6
limit 20;

select * from tarea order by id desc;

rollback;

    insert into predio(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           rol_padre,
           num_partes,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_ah_anterior,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           superficie_partes,

           rol_bc_1,
           factor_prorrateo_bc_1,
           avaluo_bc_1,
           avaluo_bc_prorrateado_1,
           unidades_bc_1,
           rol_bc_2,
           factor_prorrateo_bc_2,
           avaluo_bc_2,
           avaluo_bc_prorrateado_2,
           unidades_bc_2,

           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           factor_exencion2,
           otro,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior_hist,
           avaluo_exento_anterior_hist,
           avaluo_exento_anterior_ext,
           factor_actualizacion,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo,
           avaluo_global,
           factor_avaluo_global,
           cuota_comparacion,
           cuota_base,
           cuota_sin_benef_alza_gradual,

           -- otros
           hay_reavaluo,
           hay_sobretasa
           )
    select -2,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.num_partes,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_ah, -- cod_ah_anterior
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.superficie_terreno,
           p.superficie_partes,

           p.rol_bc_1,
           p.factor_prorrateo_bc_1,
           p.avaluo_bc_1,
           p.avaluo_bc_prorrateado_1,
           p.unidades_bc_1,
           p.rol_bc_2,
           p.factor_prorrateo_bc_2,
           p.avaluo_bc_2,
           p.avaluo_bc_prorrateado_2,
           p.unidades_bc_2,

           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.cod_exencion1,
           p.ano_exencion1,
           p.factor_exencion1,
           p.cod_exencion2,
           p.ano_exencion2,
           p.factor_exencion2,
           p.otro,
           
           coalesce(t.tasa, min(etd.tasa), min(et.tasa)), -- tasa menor anterior
           coalesce(t.tasa, max(etd.tasa), max(et.tasa)), -- tasa mayor anterior
           coalesce(t.tasa, min(ptd.tasa), min(pt.tasa)), -- tasa menor simulacion
           coalesce(t.tasa, max(ptd.tasa), max(pt.tasa)), -- tasa mayor simulacion

           p.avaluo_terreno,         -- avaluo terreno anterior
           p.avaluo_construccion,    -- avaluo construccion anterior
           p.avaluo_total,           -- avaluo total anterior
           p.avaluo_exento,          -- avaluo exento anterior
           cnt.cnt_pre_avl_exe_ajus, -- avaluo exento anterior ajustado (por que? como generar este dato,
                                     --                                  para no depender del proceso de informatica?)
           coalesce(cam.factor_actualizacion, 1),
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_periodo,
           p.avaluo_global,
           e.factor_avaluo_global,
           0, -- cuota_comparacion
           0, -- cuota_base
           0, -- cuota_sin_benef_alza_gradual

           -- otros
           0, -- hay reavaluo
           0  -- hay sobretasa
      from proceso r -- simulacion reavaluo
      join proceso c -- catastro
            on c.id = r.id_catastro
      join predio p
            on p.id_proceso = c.id
           and p.cod_comuna = ' '
      join avaluo20.eac -- eac proceso
            on eac.eac = r.eac
      join avaluo20.eac eab -- eac base
            on eab.eac = p.eac_base
      join eac_base e 
            on e.id_proceso = r.id
           and e.eac_base = p.eac_base
           and e.eac = r.eac
           and e.procesar = 1
      -- join factor_avaluo_global fag
      --       on fag.id_proceso = p_id_proceso
      --      and fag.eac_origen = p.eac_base
      left join eac_tasa etd
            on etd.eac = p.eac_base
           and etd.cod_comuna is null
           and etd.cod_destino = p.cod_destino
           and etd.tasa > 0
      left join eac_tasa et
            on et.eac = p.eac_base
           and et.cod_comuna is null
           and et.cod_destino is null
           and et.tasa > 0      
      left join proceso_tasa t
            on t.id_proceso = -2
           and t.es_final = 1
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino is null
           and t.desde_avaluo = 0
           and t.hasta_avaluo is null
           and t.tasa = 0
      left join proceso_tasa ptd
            on ptd.id_proceso = -2
           and ptd.es_final = 1
           and ptd.cod_comuna is null
           and ptd.cod_destino = p.cod_destino
           and ptd.tasa > 0
      left join proceso_tasa pt
            on pt.id_proceso = -2
           and pt.es_final = 1
           and pt.cod_comuna is null
           and pt.cod_destino is null
           and pt.tasa > 0
      left join brtmpnosne sne
            on sne.id_proceso = -2
           and sne.rol = p.rol_actual

      -- para cargar el avaluo exento anterior desde stg_contribucion,
      -- si es que existe (de lo contrario, hay que ver de donde leer el dato)
      left join avaluo20_stage.stg_contribucion cnt
            on cnt.rol = p.rol
           -- por ahora omitimos el avaluo exento de stg_contribucion
           and 1 = 2
            
      left join avaluo20.cambio_moneda cam -- cambio moneda desde eac base
            on cam.moneda1 = eab.moneda
           and cam.moneda2 = eac.moneda

     where r.id = -2
       
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt
       and (r.procesa_solo_sne = 0 or p.rol_actual = sne.rol)
     
     group by
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_ah,
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.superficie_terreno,
           p.superficie_partes,
           p.rol_bc_1,
           p.factor_prorrateo_bc_1,
           p.avaluo_bc_1,
           p.avaluo_bc_prorrateado_1,
           p.unidades_bc_1,
           p.rol_bc_2,
           p.factor_prorrateo_bc_2,
           p.avaluo_bc_2,
           p.avaluo_bc_prorrateado_2,
           p.unidades_bc_2,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.cod_exencion1,
           p.ano_exencion1,
           p.factor_exencion1,
           p.cod_exencion2,
           p.ano_exencion2,
           p.factor_exencion2,
           p.otro,
           t.tasa,
           p.avaluo_terreno,         -- avaluo terreno anterior
           p.avaluo_construccion,    -- avaluo construccion anterior
           p.avaluo_total,           -- avaluo total anterior
           p.avaluo_exento,          -- avaluo exento anterior
           cnt.cnt_pre_avl_exe_ajus, -- avaluo exento anterior ajustado (por que? como generar este dato,
           coalesce(cam.factor_actualizacion, 1),
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_periodo,
           p.avaluo_global,
           e.factor_avaluo_global
     ;

select tipo, count(*) from predio where id_proceso = 360 group by tipo order by 1;
select count(*) from predio where id_proceso = 360 and num_predio < '70000';

select rol, tipo from predio where tipo in ('BC', 'PA');

-- 2.172.714
select count(*)
  from proceso r -- simulacion reavaluo
  join proceso c -- catastro
        on c.id = r.id_catastro
  join predio p
        on p.id_proceso = c.id
      join avaluo20.eac -- eac proceso
            on eac.eac = r.eac
      join avaluo20.eac eab -- eac base
            on eab.eac = p.eac_base
      join eac_base e 
            on e.id_proceso = r.id
           and e.eac_base = p.eac_base
           and e.eac = r.eac
           -- and e.procesar = 1
 where r.id = 360;

select *
  from eac_base;
  
update eac_base set procesar = 1 where id_proceso = -1 and eac_base = '14';

commit;

select *
  from tarea
 order by id desc;
 
-- 126.487 en 332, 361
-- 125.675 con mismo avaluo
--     507 con menor avaluo
--     305 con mayor avaluo
select count(*)
  from predio p1
  join predio p0
        on p0.id_proceso = 332
       and p0.rol = p1.rol 
 where p1.id_proceso = 361
   and p1.avaluo_total = p0.avaluo_total;
   
-- 130.401
select count(*)
  from predio
 where id_proceso = 331;

select p0.rol,
       p0.avaluo_total,
       p1.avaluo_total,
       p1.avaluo_total - p0.avaluo_total dif,
       p0.avaluo_terreno,
       p1.avaluo_terreno,
       
       p0.cod_exencion1,
       p1.cod_exencion1,
       p0.cod_exencion2,
       p1.cod_exencion2,
       p0.factor_exencion,
       p1.factor_exencion
  from predio p1
  join predio p0
        on p0.id_proceso = 332
       and p0.rol = p1.rol 
 where p1.id_proceso = 361
   and p1.avaluo_total < p0.avaluo_total;
   
select id, cnt, av_total_vigente, av_total 
  from qa.v_avaluo 
 where id in (332, 361) 
 order by 1;

select id_proceso, count(*), sum(avaluo_total)
  from avaluo20.predio p
 where id_proceso in (332, 361) 
   and tipo in ('RI', 'RP')
 group by id_proceso
 order by 1;

select count(*), 
       sum(p0.avaluo_total),
       sum(p1.avaluo_total)
  from avaluo20.predio p0
  join avaluo20.predio p1
        on p1.id_proceso = 361
       and p1.rol = p0.rol 
 where p0.id_proceso = 332
   and p0.tipo in ('RI', 'RP')
   and p0.avaluo_total > p1.avaluo_total
 order by 1;

select c.nombre_comuna,
       p0.manzana,
       p0.num_predio,
       p0.avaluo_total,
       p1.avaluo_total
  from avaluo20.predio p0
  join comuna c
        on c.cod_comuna = p0.cod_comuna
  join avaluo20.predio p1
        on p1.id_proceso = 361
       and p1.rol = p0.rol 
 where p0.id_proceso = 332
   and p0.tipo in ('RI', 'RP')
   and p0.avaluo_total < p1.avaluo_total
 order by p1.avaluo_total - p0.avaluo_total desc
  into outfile 'export/avaluo_sube.csv' 
fields terminated by ',' 
lines terminated by '\n';
 
select *
  from tarea
 order by id desc;
 
select * from proceso_export;

commit;

insert into proceso_export(id_proceso) values(363);

select id_proceso,
       cod_comuna,
       manzana,
       cod_ah
  from datos_linea_terreno;

select l.rol, l.num_linea, count(*) from linea l 
       join datos_linea_terreno d on d.id_proceso = 363 and d.cod_comuna = l.cod_comuna and d.manzana = l.manzana where l.id_proceso = 363 and l.tipo_terreno = 1 and l.cod_ah is null group by l.rol, l.num_linea having count(*) = 1;

    update linea l
      left join datos_linea_terreno dlt_lin -- configurado a nivel de predio
            on dlt_lin.id_proceso = l.id_proceso
           and dlt_lin.rol = l.rol_actual
           and dlt_lin.num_linea = l.num_linea
      left join datos_linea_terreno dlt_pre -- configurado a nivel de predio
            on dlt_pre.id_proceso = l.id_proceso
           and dlt_pre.rol = l.rol_actual
           and dlt_pre.num_linea is null
      left join datos_linea_terreno dlt_man -- configurado a nivel de manzana
			on dlt_man.id_proceso = l.id_proceso
		   and dlt_man._cod_comuna = l.cod_comuna -- se usa _cod_comuna, ..., para usar el indice de unique (id_proceso, _cod_comuna, etc.)
		   and dlt_man._manzana = l.manzana
		   and dlt_man._rol = '_' -- rol is null
       set l.cod_ah                  = coalesce(dlt_lin.cod_ah,
                                                dlt_pre.cod_ah,
                                                dlt_man.cod_ah
                                                ),
           l.cod_excepcion_ext       = coalesce(dlt_lin.cod_excepcion,
                                                dlt_pre.cod_excepcion,
                                                dlt_man.cod_excepcion
                                                ),
           l.factor_excepcion_ext    = coalesce(dlt_lin.factor_excepcion, 
                                                dlt_pre.factor_excepcion, 
                                                dlt_man.factor_excepcion, 
                                                1),
           l.factor_guia_terreno_ext = coalesce(dlt_lin.factor_guia_terreno,
                                                dlt_pre.factor_guia_terreno,
                                                dlt_man.factor_guia_terreno, 
                                                1)
     where l.id_proceso = 363
       and l.cod_comuna = '16303'
       and l.manzana = '00110'
       and l.tipo_terreno = 1
       and (dlt_lin.id_proceso is not null or
            dlt_pre.id_proceso is not null or
            dlt_man.id_proceso is not null
            );

-- exportacion de contribuciones para Alejandro (falta el header)
select c.nombre_comuna,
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
       coalesce(p.tiene_bien_comun, 0),
       p.eac_base,
       p.cod_destino,
       p.cod_ubicacion,
       case when inc.id_proceso is null then 0 else 1 end as incluido,
       case when exc.id_proceso is null then 0 else 1 end as excluido,
       coalesce(p.inicio_sobretasa, ''),
       coalesce(p.fin_periodo, ''),
       p.anulacion_sobretasa,
       p.tipo_abandono,

       p.avaluo_total_anterior,
       round(p.avaluo_total_anterior * coalesce(cam.factor_actualizacion, 1)) as avaluo_total_anterior_ajustado, -- revisar!
       p.avaluo_exento_anterior,
       round(p.avaluo_exento_anterior * coalesce(cam.factor_actualizacion, 1)) as avaluo_exento_anterior_ajustado, -- revisar!
       c0.tasa1 as tasa_anterior, -- por ahora, tasa 1 (no hay habitacional!)
       c0.cuota_sin_alza_gradual as cuota_sin_alza_gradual_anterior, -- revisar!
       round(c0.cuota_sin_alza_gradual * coalesce(cam.factor_actualizacion, 1)) as cuota_sin_alza_gradual_anterior_ajustado, -- revisar!
       p.avaluo_total,
	   c1.avaluo_total as avaluo_total_ajustado,
       p.avaluo_exento,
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
        on p.id_proceso = s.id
       and p.rol = c1.rol
  join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  left join avaluo20.brtmpnosne inc
        on inc.id_proceso = s.id
       and inc.rol = p.rol_actual
  left join avaluo20.brsimsobretasa exc
        on exc.id_proceso = s.id
       and exc.rol = p.rol 
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = c1.rol          

 order by c.nombre_comuna,
       p.rol
;