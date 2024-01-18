select c.nombre comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case when p.tiene_bien_comun then 'copropiedad'
	        when p.tipo = 'RI' then 'individual' 
	        when p.tipo = 'RP' then 'padre'
	        when p.tipo = 'PA' then 'hijo'
	        when p.tipo = 'BC' then 'bien común'
            else '' 
       end tipo,
       p.tiene_bien_comun,
       p.eac_base,
       eab.moneda,
       p.cod_destino,
       ps.cod_ubicacion,
       sne.aplica_sobretasa,
       case when ss.rol is not null then '1' else '' end as sin_sobretasa,
       p.inicio_sobretasa,
       p.fin_periodo,
       p.anulacion_sobretasa,
       p.tipo_abandono,
       p.avaluo,
       aa.avaluo,
       p.avaluo_exento_dw,
       p.moneda_avaluo_exento_dw,
       aa.avaluo_exento,
       a.avaluo,
       e.avaluo_exento,
       e.tipo_avaluo_exento,
       t.tasa1,
       coalesce(ipc_eac.factor_actualizacion, 1.0) ipc_eac,
       ts.tasa1,
       s.cuota_base_minima,
       coalesce(ipc_sim.factor_actualizacion, 1.0) ipc_sim,
       cs.cuota_sin_alza_gradual cuota_comparacion,
       cb.cuota_base,
       sag.cuota_semestral sag,
       sem1.adicional,
       case when sem1.sobretasa > 0 then 1 else 0 end aplica_sobretasa,
       sem1.sobretasa,
       sem1.neta,
       sem2.neta,
       sem1.total,
       sem2.total
  from v_ultima_simulacion s
  join av30_proceso.eac eac
        on eac.eac = s.eac 
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro 
       and p.tipo in ('RI', 'RP')
       -- and p.tipo = 'RI'
       -- and p.tipo = 'RP'       
       -- and p.eac_base = '15'
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna 
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo 
       and ps.rol = p.rol
  left join av30_catastro.predio_avaluo_ajust aa
        on aa.id_proceso = s.id_catastro 
       and aa.rol = p.rol
  left join av30_param_predio.sne sne
        on sne.id_proceso = s.id_avaluo 
       and sne.rol = p.rol
  left join av30_param_giro.sin_sobretasa ss 
        on ss.id_proceso = s.id_avaluo 
       and ss.rol = p.rol
  left join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e 
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol
  left join av30_catastro.cuota_sag cs 
        on cs.id_proceso = s.id_catastro 
       and cs.rol = p.rol
  left join av30_simulacion.cuota_base cb 
        on cb.id_proceso = s.id 
       and cb.rol = p.rol
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id 
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral sem1
        on sem1.id_proceso = s.id 
       and sem1.rol = p.rol
       and sem1.cuota = 1
  left join av30_simulacion.cuota_semestral sem2
        on sem2.id_proceso = s.id 
       and sem2.rol = p.rol
       and sem2.cuota = 2
  left join av30_proceso.tasas t
        on t.eac = p.eac_base 
       and t.cod_comuna = p.cod_comuna 
       and t.cod_destino = p.cod_destino 
  left join av30_param_giro.tasas ts
        on ts.id_proceso = s.id 
       and ts.cod_comuna = p.cod_comuna 
       and ts.cod_destino = p.cod_destino 
  left join av30_general.cambio_moneda ipc_eac
        on ipc_eac.moneda1 = eab.moneda 
       and ipc_eac.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_sim
        on ipc_sim.moneda1 = eac.moneda 
       and ipc_sim.moneda2 = s.moneda_simulacion 
 -- where p.eac_base = '15'
 -- where a.avaluo = 0
 -- where a.avaluo = e.avaluo_exento
 -- where cb.cuota_comparacion < cb.cuota_base and sem1.neta > 0 and sem1.concepto = '2'
 -- where sem1.adicional > 0
 -- where sem1.sobretasa > 0
 -- where ss.rol is not null
 where sne.id_proceso is not null
   and ss.id_proceso is null
   and coalesce(ps.cod_ubicacion, p.cod_ubicacion) = 'U'
   -- and p.anulacion_sobretasa in ('T', 'U') -- condicion anulacion
   -- and p.tipo_abandono in ('F', 'S')       -- condicion abandono (alternativa a anulacion)
 -- where sem1.concepto = '2'
 order by p.rol
 limit 30;
 