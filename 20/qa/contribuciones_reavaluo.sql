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

-- 44.166
select count(*) 
  from predio p 
  join contribucion c0 
        on c0.id_proceso = 316 
       and c0.rol = p.rol 
       and c0.cuota_sin_benef_alza_gradual = 0
  join predio p0
        on p0.id_proceso = c0.id_proceso
       and p0.rol = p.rol
       and p0.avaluo_total - p0.avaluo_exento > 0
 where p.id_proceso = 332;
 
-- 84.473
select count(*) 
  from predio p 
  join contribucion c0 
        on c0.id_proceso = 316 
       and c0.rol = p.rol 
       and c0.cuota_sobretasa_ext > 0 
 where p.id_proceso = 332;
 
update contribucion c0
  join predio p
        on p.id_proceso = 332
       and p.rol = c0.rol
  join predio p0
        on p0.id_proceso = c0.id_proceso
       and p0.rol = c0.rol
       and p0.avaluo_total - p0.avaluo_exento > 0
   set c0.cuota_sin_benef_alza_gradual = (p0.avaluo_total - p0.avaluo_exento) * 1.042
 where c0.id_proceso = 316
   and c0.cuota_sin_benef_alza_gradual = 0;

