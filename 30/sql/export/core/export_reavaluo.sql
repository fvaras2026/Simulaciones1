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
select prc.cod_comuna,
       prc.manzana,
       prc.num_predio,
       rpad(substr(coalesce(trim(coalesce(dir.direccion, prc.direccion)), ' '), 1, 60), 60, ' ') direccion,
       coalesce(prc.cod_destino, ' ') destino,
       coalesce(pre.cod_ubicacion, ' ') ubicacion,
       lpad(cast(round(coalesce(ipc.factor_actualizacion, 1) * coalesce(ava.avaluo, 0)) as char), 15, '0') avaluo,
       lpad(cast(round(coalesce(ipc.factor_actualizacion, 1) * coalesce(ave.avaluo_exento, 0)) as char), 15, '0') avaluo_exento,
       lpad(cast(coalesce(round(cnt.total / 2.0), 0) as char), 15, '0') cuota1,
       lpad(cast(coalesce(round(cnt.total_sin_beneficios / 2.0), 0) as char), 15, '0') sin_alza_gradual,
       cast(coalesce(cnt.alza_gradual_aplica, 0) as char) as alza_gradual,
       '' as dummy -- para agregar un pipe al final
  from avaluo30.v_ultima_simulacion sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac eac
        on eac.eac = sav.eac
  join av30_catastro.predio prc
        on prc.id_proceso = sco.id_catastro
       and prc.tipo in ('RI', 'RP')
       -- and prc.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'
  left join av30_catastro.direccion dir
        on dir.rol = prc.rol
  join av30_simulacion.predio pre -- predio anterior (catastro)
        on pre.id_proceso = sav.id
       and pre.rol = prc.rol
  left join av30_simulacion.cuota_semestral cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = prc.rol
       and cnt.cuota = 1
  left join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol 
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id
       and ave.rol = prc.rol 
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac destino a moneda actual
        on ipc.moneda1 = eac.moneda
       and ipc.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 -- where sco.id = 334
 order by 1, 2, 3
  -- into outfile 'E:/Reavaluo_SNE_2023/REA_ROLCOBRO.txt' 
  into outfile 'E:/REAV_SNE_2024/core/REA_ROLCOBRO.txt' 
fields terminated by '|' 
 lines terminated by '\n';
