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
       cnt.cuota_neta1 as neta,
       cnt.cuota_adicional1 as sobretasa_bfiscal,
       cnt.cuota_sobretasa1 as sobretasa,
       cnt.cuota1 as cuota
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
       cnt.cuota_neta2 as neta,
       cnt.cuota_adicional2 as sobretasa_bfiscal,
       cnt.cuota_sobretasa2 as sobretasa,
       cnt.cuota2 as cuota
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.contribucion cnt
        on cnt.id_proceso = sav.id
       and cnt.cuota2 > 0

       -- para filtrar por comuna
       -- and cnt.cod_comuna = '01101'
       
 order by 1

) t

 -- where sco.id = 334

  into outfile 'export/BRTMPCARCO.csv' 
fields terminated by '|' optionally enclosed by '"'
 lines terminated by '\n';
