/*
select concat(
           pre.rol,
           rpad(substr(prc.direccion, 1, 60), 60, ' '),
           coalesce(pre.cod_destino, ' '),
           coalesce(pre.cod_ubicacion, ' '),
           lpad(cast(pre.avaluo_total as char), 15, '0'),
           lpad(cast(pre.avaluo_exento as char), 15, '0'),
           lpad(cast(cnt.cuota1 as char), 15, '0'),
           lpad(cast(cnt.cuota_sin_benef_alza_gradual as char), 15, '0'),
           cnt.cuota1_concepto
       ) data
*/
select pre.cod_comuna,
       pre.manzana,
       pre.num_predio,
       rpad(substr(coalesce(trim(prc.direccion), ' '), 1, 60), 60, ' ') direccion,
       coalesce(pre.cod_destino, ' ') destino,
       coalesce(pre.cod_ubicacion, ' ') ubicacion,
       lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_total, 0)) as char), 15, '0') avaluo,
       lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_exento, 0)) as char), 15, '0') avaluo_exento,
       lpad(cast(coalesce(round(cnt.cuota1 / 2.0), 0) as char), 15, '0') cuota1,
       lpad(cast(coalesce(round(cnt.cuota1_sin_alza_gradual / 2.0), 0) as char), 15, '0') sin_alza_gradual,
       case when cnt.cuota1_concepto = '2' then '1' else '0' end as alza_gradual,
       '' as dummy -- para agregar un pipe al final
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda
 -- where sco.id = 334
 order by 1, 2, 3
  -- into outfile 'E:/Reavaluo_SNE_2023/REA_ROLCOBRO.txt' 
  into outfile 'export/REA_ROLCOBRO.txt' 
fields terminated by '|' 
 lines terminated by '\n';
