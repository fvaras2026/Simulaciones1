select concat(
         cnt.rol,
         case when cnt.cuota = 1 then '010' else '011' end,     -- correl
         cast(cnt.cuota as char),                               -- orden_rol
         case when cnt.cuota = 1 then '1 Y 2' else '3 Y 4' end, -- glosa (TODO: generalizar para casos con mas cuotas)
         eac.ano,
         lpad(cast(coalesce(round(cnt.neta      / 2.0), 0) as char), 13, '0'), -- neta
         lpad(cast(coalesce(round(cnt.adicional / 2.0), 0) as char), 13, '0'), -- sobretasa bfiscal
         lpad(cast(coalesce(round(cnt.sobretasa / 2.0), 0) as char), 13, '0'), -- sobretasa
         lpad(cast(round(cnt.total              / 2.0)     as char), 13, '0')  -- cuota
       )
  from avaluo30.v_ultima_simulacion sco
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc
        on prc.id_proceso = sav.id_catastro
  left join av30_simulacion.cuota_semestral cnt
        on cnt.id_proceso = sav.id
       and cnt.rol = prc.rol
       and cnt.cuota in (1, 2) -- revisar si hay tope, en procesos con mas de 2 cuota semestrales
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
 where cnt.cuota = 1
    or (coalesce(prc.ano_vigencia_desde, 0) <= coalesce(eac.ano, 3000) and 
        cnt.alza_gradual_aplica = 1) -- cuotas 2 en adelante, solo se exportan cuando hay alza gradual
 order by 1
 -- where sco.id = 334
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARCO.txt' 
fields terminated by '|' 
 lines terminated by '\n';
