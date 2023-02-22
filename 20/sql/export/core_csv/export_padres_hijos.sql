select 'comuna_predio_cnp',
       'manzana_predio_cnp',
       'num_predio_cnp',
       'correlativo',
       'manzana_hijo_cnp',
       'predio_hijo_cnp',
       'avaluo_terreno',
       'avaluo_construccion',
       'avaluo_total',
       'avaluo_exento'

 union all

select 
           cod_comuna_cnp,
           manzana_cnp,
           num_predio_cnp,
           correl,
           manzana_hijo,
           predio_hijo,
           lpad(cast(avaluo_terreno as char), 15, '0'),
           lpad(cast(avaluo_construccion as char), 15, '0'),
           lpad(cast(avaluo_total as char), 15, '0'),
           lpad(cast(avaluo_exento as char), 15, '0')
       
  from (
select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       lpad(cast((count(p0.rol) + 100) as char), 3, '0') correl,
       substr(pre.rol, 6, 5) manzana_hijo,
       substr(pre.rol, 11, 5) predio_hijo,
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_terreno)      avaluo_terreno,
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_construccion) avaluo_construccion,
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_total)        avaluo_total,
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_exento)       avaluo_exento
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       and pre.tipo = 'PA'

       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'

  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda

  left join predio p0 -- predios hijos anteriores
        on p0.id_proceso = pre.id_proceso
       and p0.tipo = 'PA'
       and p0.rol_padre = pre.rol_padre
       and p0.rol < pre.rol
 group by pre.rol_padre,
       pre.rol,
       substr(pre.rol, 6, 5),
       substr(pre.rol, 11, 5),
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_terreno),
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_construccion),
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_total),
       round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_exento)
 order by pre.rol_padre,
       pre.rol) data

 -- where sco.id = 334

  into outfile 'export/BRTMPCARPH.csv' 
fields terminated by '|'
 lines terminated by '\n';
