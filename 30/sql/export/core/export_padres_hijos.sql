select concat(
           rol_padre,
           correl,
           manzana_hijo,
           predio_hijo,
           lpad(cast(avaluo_terreno as char), 15, '0'),
           lpad(cast(avaluo_construccion as char), 15, '0'),
           lpad(cast(avaluo_total as char), 15, '0'),
           lpad(cast(avaluo_exento as char), 15, '0')
       ) data
  from (
select prc.rol_padre,
       lpad(cast((count(p0.rol) + 100) as char), 3, '0') correl,
       substr(prc.rol, 6, 5) manzana_hijo,
       substr(prc.rol, 11, 5) predio_hijo,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo_terreno, 0))      avaluo_terreno,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo_construccion, 0)) avaluo_construccion,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo, 0))              avaluo_total,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ave.avaluo_exento, 0))       avaluo_exento
  from avaluo30.v_ultima_simulacion sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc
        on prc.id_proceso = sav.id_catastro
       and prc.tipo = 'PA'
       -- para filtrar por comuna
       -- and prx.cod_comuna = '01101'
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id_avaluo
       and ava.rol = prc.rol
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id_avaluo
       and ave.rol = prc.rol
  left join av30_catastro.predio p0 -- predios hijos anteriores
        on p0.id_proceso = sav.id_catastro
       and p0.tipo = 'PA'
       and p0.rol_padre = prc.rol_padre
       and p0.rol < prc.rol
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 group by prc.rol_padre,
       prc.rol,
       substr(prc.rol, 6, 5),
       substr(prc.rol, 11, 5),
       round(coalesce(cam.factor_actualizacion, 1) * ava.avaluo_terreno),
       round(coalesce(cam.factor_actualizacion, 1) * ava.avaluo_construccion),
       round(coalesce(cam.factor_actualizacion, 1) * ava.avaluo),
       round(coalesce(cam.factor_actualizacion, 1) * ave.avaluo_exento)
 order by prc.rol_padre,
       prc.rol) data
 -- where sco.id = 334
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARPH.txt' 
fields terminated by '|' 
 lines terminated by '\n';
