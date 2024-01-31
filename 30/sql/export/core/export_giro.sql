select concat(
         prc.rol,
         case when coalesce(cnt.cuota, 1) = 1 then '010' else '011' end,     -- correl
         cast(coalesce(cnt.cuota, 1) as char),                               -- orden_rol
         case when coalesce(cnt.cuota, 1) = 1 then '1 Y 2' else '3 Y 4' end, -- glosa (TODO: generalizar para casos con mas cuotas)
         eac.ano,
         lpad(cast(coalesce(round(cnt.neta      / 2.0), 0) as char), 13, '0'), -- neta
         lpad(cast(coalesce(round(cnt.adicional / 2.0), 0) as char), 13, '0'), -- sobretasa bfiscal
         lpad(cast(coalesce(round(cnt.sobretasa / 2.0), 0) as char), 13, '0'), -- sobretasa
         lpad(cast(coalesce(round(cnt.total     / 2.0), 0) as char), 13, '0')  -- cuota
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
  left join av30_simulacion.cuota_semestral cn0 -- cuota 1, para tomar de aca la indicacion de alza gradual
        on cn0.id_proceso = sav.id
       and cn0.rol = prc.rol
       and cn0.cuota = 1
 where coalesce(cnt.cuota, 1) = 1
    or (coalesce(prc.ano_vigencia_desde, 0) <= coalesce(eac.ano, 3000) and 
        cn0.alza_gradual_aplica = 1) -- cuotas 2 en adelante, solo se exportan cuando hay alza gradual
 order by 1
 -- where sco.id = 334
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARCO.txt' 
fields terminated by '|' 
 lines terminated by '\n';
