select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'comuna_actual',
       'manzana_actual',
       'predio_actual',
       'nombre_comuna_actual',
       'propietario',
       'destino',
       'descripcion_destino',
       'rut_propietario',
       'dv_propietario',
       'avaluo_total',
       'num_carta',
       'contribucion_sin_beneficio',
       'tipo_camino',
       'distancia_camino',
       'ajuste_distancia'

 union all

select * from (

select 
           pre.cod_comuna_cnp,
           pre.manzana_cnp,
           pre.num_predio_cnp,
           pre.cod_comuna,
           pre.manzana,
           pre.num_predio,
           rpad(substr(cmn.nombre_comuna, 1, 40), 40, ' '),
           case when trim(coalesce(prc.propietario, '')) = '' or trim(prc.propietario) like '---%---'
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(coalesce(pre.cod_destino, ' '), 2, ' '),
           rpad(substr(coalesce(dst.descripcion, ' '), 1, 25), 25, ' '),
           lpad(substr(coalesce(prc.rut_propietario_num, '0'), 1, 9), 9, '0'),
           coalesce(prc.rut_propietario_dv, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_total, 0)) as char), 15, '0'),
           case when cnt.es_afecto is null or eac.ano is null or pre.ano_vigencia_desde is null then '00'
                when cnt.es_afecto = 0 and eac.ano <= pre.ano_vigencia_desde then '03' -- exento, recien incluido
                when cnt.es_afecto = 0 and 0 < cnt.cuota_anterior            then '02' -- exento, anteriormente afecto
                when cnt.es_afecto = 0                                       then '01' -- exento, anteriormente exento
                when cnt.es_afecto = 1 and eac.ano <= pre.ano_vigencia_desde then '06' -- afecto, recien incluido
                when cnt.es_afecto = 1 and cnt.alza_gradual1_aplica = 1      then '05' -- afecto, con alza gradual
                else                                                              '04' -- afecto, sin alza gradual
           end,                  -- num carta
           lpad(cast(coalesce(round(cnt.cuota1_sin_alza_gradual / 2.0), 0) as char), 13, '0'),
           lpad(' ', 25, ' '),   -- tipo camino, TODO: generalizar! (por ahora, blanco para SNE)
           '000',                -- distancia camino, TODO: generalizar! (por ahora, 0 para SNE)
           '0100'                -- ajuste, TODO: obtener ajuste de distancia
       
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
  join avaluo20.comuna cmn
        on cmn.cod_comuna = pre.cod_comuna
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.destino dst
        on dst.cod_destino = pre.cod_destino

  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda

 -- where sco.id = 334
 
 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa

 union all

select 
           par.cod_comuna_cnp,
           par.manzana_cnp,
           par.num_predio_cnp,
           par.cod_comuna,
           par.manzana,
           par.num_predio,
           rpad(substr(cmn.nombre_comuna, 1, 40), 40, ' '),
           case when trim(coalesce(prc.propietario, '')) = '' or trim(prc.propietario) like '---%---'
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(coalesce(par.cod_destino, ' '), 2, ' '),
           rpad(substr(coalesce(dst.descripcion, ' '), 1, 25), 25, ' '),
           lpad(substr(coalesce(prc.rut_propietario_num, '0'), 1, 9), 9, '0'),
           coalesce(prc.rut_propietario_dv, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(par.avaluo_total, 0)) as char), 15, '0'),
           '07',                 -- num carta
           lpad('0', 13, '0'),
           lpad(' ', 25, ' '),   -- tipo camino, TODO: generalizar! (por ahora, blanco para SNE)
           '000',                -- distancia camino, TODO: generalizar! (por ahora, 0 para SNE)
           '0100'                -- ajuste, TODO: obtener ajuste de distancia

  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       and pre.tipo = 'RP' 
       -- and pre.ano_vigencia_desde < eac.ano

       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'

  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.predio par
        on par.id_proceso = sav.id
       and par.tipo = 'PA'
       and par.rol_padre = pre.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = par.cod_comuna
  left join avaluo20.destino dst
        on dst.cod_destino = par.cod_destino

  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda

 order by 1, 2, 3

) t

  into outfile 'export/BRTMPCARE1.csv' 
fields terminated by '|' optionally enclosed by '"'
 lines terminated by '\n';
