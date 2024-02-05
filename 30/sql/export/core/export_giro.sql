select concat(
         p.rol,
         lpad(cast(coalesce(cs.cuota, 1) + 9 as char), 3, '0'),                   -- correl
         cast(coalesce(cs.cuota, 1) as char),                                     -- orden_rol
         case when coalesce(cs.cuota, 1) mod 2 = 1 then '1 Y 2' else '3 Y 4' end, -- glosa
         eac.ano + floor((coalesce(cs.cuota, 1) - 1) / 2),                        -- ano cuota
         lpad(cast(coalesce(round(cs.neta      / 2.0), 0) as char), 13, '0'),     -- neta
         lpad(cast(coalesce(round(cs.adicional / 2.0), 0) as char), 13, '0'),     -- sobretasa bfiscal
         lpad(cast(coalesce(round(cs.sobretasa / 2.0), 0) as char), 13, '0'),     -- sobretasa
         lpad(cast(coalesce(round(cs.total     / 2.0), 0) as char), 13, '0')      -- cuota
       )
  from avaluo30.v_ultima_simulacion s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  left join av30_simulacion.cuota_semestral cs1 -- cuota 1, para tomar de aca la indicacion de alza gradual
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
  left join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id
       and cs.rol = p.rol
       and (cs.cuota = 1 or
            (coalesce(p.ano_vigencia_desde, 0) <= coalesce(eac.ano, 3000) and cs1.alza_gradual_aplica = 1) -- cuotas 2 en adelante, solo se exportan cuando hay alza gradual
           ) 
       -- para filtrar por comuna
       -- and cs.cod_comuna = '01101'
 order by p.rol, cs.cuota
 -- where sco.id = 334
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARCO.txt' 
fields terminated by '|' 
 lines terminated by '\n';
