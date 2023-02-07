select concat(
           rol,
           correl,
           orden_rol,
           glosa,
           cast(ano as char),
           lpad(cast(coalesce(neta, 0) as char), 13, '0'),
           lpad(cast(coalesce(sobretasa_bfiscal, 0) as char), 13, '0'),
           lpad(cast(coalesce(sobretasa, 0) as char), 13, '0'),
           lpad(cast(cuota as char), 13, '0')
       ) data
  from (
select cnt.rol,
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
select cnt.rol,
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
       
       ) t
 order by 1

 -- where sco.id = 334

  into outfile 'export/BRTMPCARCO.txt' 
fields terminated by ';' 
 lines terminated by '\n';
