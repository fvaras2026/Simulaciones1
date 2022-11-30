select concat(
           rol,
           correl,
           orden_rol,
           glosa,
           cast(ano as char),
           lpad(cast(coalesce(neta, 0) as char), 13, '0'),
           lpad(cast(coalesce(sobretasa_0275, 0) as char), 13, '0'),
           lpad(cast(coalesce(sobretasa, 0) as char), 13, '0'),
           lpad(cast(cuota as char), 13, '0')
       ) data
  from (
select cnt.rol,
       '001' as correl,
       ' ' as orden_rol,
       'cta 1' as glosa,
       eac.ano,
       cnt.cuota_neta1 as neta,
       -- cnt.cuota_sobretasa_0275 sobretasa_0275,
       cnt.cuota_adicional as sobretasa_0275,
       cnt.cuota_sobretasa as sobretasa,
       cnt.cuota1 as cuota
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
       -- cnt.cuota_sobretasa_0275 as sobretasa_0275,
       cnt.cuota_adicional as sobretasa_0275,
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
 order by 1

 -- where sco.id = 334

  into outfile 'export/giro.txt' 
fields terminated by ';' 
 lines terminated by '\n';
