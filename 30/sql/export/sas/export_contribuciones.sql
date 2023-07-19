select 'id_simulacion_avaluo',
       'id_simulacion_contrib',
       'simulacion',
       -- 'simulado',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'cod_comuna',
       'comuna',
       'cod_direccion_regional',
       'direccion_regional',
       'cod_ah',
       'manzana',
       'num_predio',
       'cod_destino',
       'destino',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'factor_exencion',
       'cod_exencion',
       'avaluo_terreno_anterior',
       'avaluo_construccion_anterior',
       'avaluo_total_anterior',
       'avaluo_exento_anterior',
       'avaluo_terreno_simulado',
       'avaluo_construccion_simulado',
       'avaluo_total_simulado',
       'avaluo_exento_simulado',
       'avaluo_terreno',
       'avaluo_construccion',
       'avaluo_total',
       'avaluo_exento',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_alza_gradual',
       'cont_adicional',
       'cont_sobretasa',
       'cont_concepto_anterior',
       'cont_cuota1_concepto',
       'cont_cuota2_concepto',
       'cont_neta_1',
       'cont_neta_2',
       'cont_neta_8',
       'tiene_bam',
       'cuota1',
       'cuota2',
       'cuota8',
       'cont_neta_anterior',
       'cont_neta_1_simulado',
       'cont_neta_2_simulado',
       'cuota_anterior',
       'cuota1_simulado',
       'cuota2_simulado',
       'ipc_hasta_eac'

/*
 union all

select sav.id as id_simulacion_avaluo,
       s.id as id_simulacion_contrib,
       s.simulacion as simulacion,
       0 as simulado,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       p.cod_comuna,
       cmn.nombre as comuna,
       cmn.cod_direccion_regional,
       dr.nombre as direccion_regional,
       coalesce(pe.cod_ah, '') as cod_ah,
       p.manzana,
       p.num_predio,
       coalesce(p.cod_destino, '') as cod_destino,
       coalesce(des.nombre, '') as destino,
       coalesce(p.ano_vigencia_desde, '') as ano_vigencia_desde,
       coalesce(p.ano_vigencia_hasta, '') as ano_vigencia_hasta,
       coalesce(p.factor_exencion, ''),
       coalesce(p.cod_exencion, ''),
       0 as avaluo_terreno_anterior,
       0 as avaluo_construccion_anterior,
       0 as avaluo_total_anterior,
       0 as avaluo_exento_anterior,
       0 as avaluo_terreno_simulado,
       0 as avaluo_construccion_simulado,
       0 as avaluo_total_simulado,
       0 as avaluo_exento_simulado,
       coalesce(p.avaluo_terreno, ''),
       coalesce(p.avaluo_construccion, ''),
       coalesce(p.avaluo, ''),
       coalesce(p.avaluo_exento, ''),
       0 as cuota_comparacion,
       0 as cuota_base,
       0 as cuota_sin_alza_gradual,
       coalesce(cc1.adicional, ''),
       -- coalesce(case when cc1.sobretasa > 0 then 1 else 0 end, ''), -- tiene sobretasa
       coalesce(cc1.sobretasa, ''),
       '' as concepto_anterior,
       '' as cuota1_concepto,
       '' as cuota2_concepto,
       coalesce(cc1.neta, ''),
       coalesce(cc2.neta, ''),
       0 as cuota_neta8,
       0 as bam_aplica,
       coalesce(cc1.total, ''),
       coalesce(cc2.total, ''),
       coalesce(cc2.total, ''), -- cuota 8
       0 as cuota_neta2_anterior,
       coalesce(cc1.neta, ''),
       coalesce(cc2.neta, ''),
       '' as cuota_anterior,
       coalesce(cc1.total, ''),
       coalesce(cc2.total, ''),
       coalesce(ipc_eac.factor_actualizacion, 1)
  from avaluo30.proceso_export exp
  join av30_proceso.proceso s   -- proceso contribuciones
        on s.id = exp.id_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = s.id_avaluo
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio p   -- predio catastro
        on p.id_proceso = s.id_catastro
       and p.ano_vigencia_desde <= eac.ano
  join avaluo30.conjunto_predios cp
        on cp.id_conjunto = 1
       and cp.rol = p.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_catastro_ext.predio pe   -- predio catastro
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro.cuota cc1       -- cuota catastro (vigente)
        on cc1.id_proceso = s.id_catastro
       and cc1.rol = p.rol
       and cc1.num_cuota = 1
  left join av30_catastro.cuota cc2       -- cuota catastro (vigente)
        on cc2.id_proceso = s.id_catastro
       and cc2.rol = p.rol
       and cc2.num_cuota = 2
  left join av30_general.comuna cmn 
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dr 
        on dr.codigo = cmn.cod_direccion_regional
  left join av30_general.destino des 
        on des.codigo = p.cod_destino
  left join avaluo20.eac eab
        on eab.eac = p.eac_base
  left join avaluo20.cambio_moneda ipc_eac -- cambio moneda desde eac vigente a eac destino
        on ipc_eac.moneda1 = eab.moneda
       and ipc_eac.moneda2 = eac.moneda
*/

 union all

select sav.id as id_simulacion_avaluo,
       s.id as id_simulacion_contrib,
       s.simulacion as simulacion,
       -- 1 as simulado,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       p.cod_comuna,
       cmn.nombre as comuna,
       cmn.cod_direccion_regional,
       dr.nombre as direccion_regional,
       coalesce(pe.cod_ah, '') as cod_ah,
       p.manzana,
       p.num_predio,
       coalesce(p.cod_destino, '') as cod_destino,
       coalesce(des.nombre, '') as destino,
       coalesce(p.ano_vigencia_desde, '') as ano_vigencia_desde,
       coalesce(p.ano_vigencia_hasta, '') as ano_vigencia_hasta,
       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),
       coalesce(p.avaluo_terreno, ''),
       coalesce(p.avaluo_construccion, ''),
       coalesce(p.avaluo, ''),
       coalesce(p.avaluo_exento, ''),
       coalesce(a.avaluo_terreno, ''),
       coalesce(a.avaluo_construccion, ''),
       coalesce(a.avaluo, ''),
       coalesce(e.avaluo_exento, ''),
       coalesce(a.avaluo_terreno, ''),
       coalesce(a.avaluo_construccion, ''),
       coalesce(a.avaluo, ''),
       coalesce(e.avaluo_exento, ''),
       coalesce(cb.cuota_comparacion, ''),
       coalesce(cb.cuota_base, ''),
       coalesce(sag.cuota_semestral, ''),
       coalesce(cs1.adicional, ''),
       coalesce(cs1.sobretasa, ''),
       '' as concepto_anterior,
       coalesce(cs1.concepto, ''),
       coalesce(cs2.concepto, ''),
       coalesce(cs1.neta, ''),
       coalesce(cs2.neta, ''),
       coalesce(cs2.neta, ''), -- cuota 8
       coalesce(cs1.bam_aplica, ''),
       coalesce(cs1.total, ''),
       coalesce(cs2.total, ''),
       coalesce(cs2.total, ''), -- cuota 8
       coalesce(cs2.neta, cs1.neta, ''),
       coalesce(cs1.neta, ''),
       coalesce(cs2.neta, ''),
       coalesce(cs2.total, cs1.total, ''),
       coalesce(cs1.total, ''),
       coalesce(cs2.total, ''),
       coalesce(ipc_eac.factor_actualizacion, 1)
  from avaluo30.proceso_export exp
  join av30_proceso.proceso s   -- proceso contribuciones
        on s.id = exp.id_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = s.id_avaluo
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio p   -- predio catastro
        on p.id_proceso = s.id_catastro
       and p.ano_vigencia_desde <= eac.ano
  join avaluo30.conjunto_predios cp
        on cp.id_conjunto = 1
       and cp.rol = p.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  join av30_simulacion.cuota_base cb            -- cuota base simulacion
        on cb.id_proceso = s.id
       and cb.rol = p.rol
  left join av30_simulacion.cuota_sag sag       -- cuota sin alza gradual
        on sag.id_proceso = s.id
       and sag.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1 -- cuota semestral simulacion
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
  left join av30_simulacion.cuota_semestral cs2 -- cuota semestral simulacion
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
       and cs2.cuota = 2
  left join av30_catastro_ext.predio pe   -- predio catastro
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = s.id_avaluo
       and ef.rol = p.rol
  left join av30_catastro.cuota cc1       -- cuota catastro (vigente)
        on cc1.id_proceso = s.id_catastro
       and cc1.rol = p.rol
       and cc1.num_cuota = 1
  left join av30_catastro.cuota cc2       -- cuota catastro (vigente)
        on cc2.id_proceso = s.id_catastro
       and cc2.rol = p.rol
       and cc2.num_cuota = 2
  left join av30_general.comuna cmn 
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dr 
        on dr.codigo = cmn.cod_direccion_regional
  left join av30_general.destino des 
        on des.codigo = p.cod_destino
  left join avaluo20.eac eab
        on eab.eac = p.eac_base
  left join avaluo20.cambio_moneda ipc_eac -- cambio moneda desde eac vigente a eac destino
        on ipc_eac.moneda1 = eab.moneda
       and ipc_eac.moneda2 = eac.moneda

  into outfile 'export/sas/contribuciones.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
