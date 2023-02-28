select 'comuna_predio_cnp',
       'manzana_predio_cnp',
       'num_predio_cnp',
       'correlativo',
       'orden_rol',
       'glosa_cuota',
       'ano_cuota',
       'contribucion_neta',
       'sobretasa_fiscal',
       'sobretasa_sne',
       'cuota'

 union all

select 
           cod_comuna_cnp,
           manzana_cnp,
           num_predio_cnp,
           correl,
           orden_rol,
           glosa,
           cast(ano as char),
           lpad(cast(coalesce(neta, 0) as char), 13, '0'),
           lpad(cast(coalesce(sobretasa_bfiscal, 0) as char), 13, '0'),
           lpad(cast(coalesce(sobretasa, 0) as char), 13, '0'),
           lpad(cast(cuota as char), 13, '0')
       
  from (
select cnt.cod_comuna_cnp,
       cnt.manzana_cnp,
       cnt.num_predio_cnp,
       '010' as correl,
       '1' as orden_rol,
       '1 Y 2' as glosa,
       eac.ano,
       round(cnt.cuota_neta1 / 2.0) as neta,
       round(cnt.cuota_adicional1 / 2.0) as sobretasa_bfiscal,
       round(cnt.cuota_sobretasa1 / 2.0) as sobretasa,
       round(cnt.cuota1 / 2.0) as cuota
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.contribucion cnt
        on cnt.id_proceso = sav.id
       and cnt.cuota1 > 0

       -- para filtrar por comuna
       -- and cnt.cod_comuna = '01101'

 union
select cnt.cod_comuna_cnp,
       cnt.manzana_cnp,
       cnt.num_predio_cnp,
       '011' as correl,
       '2' as orden_rol,
       '3 Y 4' as glosa,
       eac.ano as ano,
       round(cnt.cuota_neta2 / 2.0) as neta,
       round(cnt.cuota_adicional2 / 2.0) as sobretasa_bfiscal,
       round(cnt.cuota_sobretasa2 / 2.0) as sobretasa,
       round(cnt.cuota2 / 2.0) as cuota
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.contribucion cnt
        on cnt.id_proceso = sav.id
       and cnt.cuota2 > 0

  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       and pre.rol = cnt.rol

       -- para filtrar por comuna
       -- and cnt.cod_comuna = '01101'
/*
tipo carta:
           case when cnt.es_afecto is null or eac.ano is null or pre.ano_vigencia_desde is null then '00'
                when cnt.es_afecto = 0 and eac.ano <= pre.ano_vigencia_desde then '03' -- exento, recien incluido
                when cnt.es_afecto = 0 and 0 < cnt.cuota_anterior            then '02' -- exento, anteriormente afecto
                when cnt.es_afecto = 0                                       then '01' -- exento, anteriormente exento
                when cnt.es_afecto = 1 and eac.ano <= pre.ano_vigencia_desde then '06' -- afecto, recien incluido
                when cnt.es_afecto = 1 and cnt.alza_gradual1_aplica = 1      then '05' -- afecto, con alza gradual
                else                                                              '04' -- afecto, sin alza gradual
           end

para tipos de carta 4 y 6, solo se despliega linea correspondiente a cuotas 1 y 2
*/

 where cnt.es_afecto is null 
    or eac.ano is null 
    or pre.ano_vigencia_desde is null
    or cnt.es_afecto = 0                                                   -- cartas 1, 2 y 3
    or (pre.ano_vigencia_desde < eac.ano and cnt.alza_gradual1_aplica = 1) -- carta 5

 order by 1, 2, 3, 4

) t

 -- where sco.id = 334

  into outfile 'export/BRTMPCARCO.csv' 
fields terminated by '|' optionally enclosed by '"'
 lines terminated by '\n';
