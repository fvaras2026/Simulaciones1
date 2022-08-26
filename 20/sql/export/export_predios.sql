use avaluo20;

select 'id_proceso',
       'simulacion',
       'simulado',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'cod_comuna',
       'comuna',
       'cod_direccion_regional',
       'direccion_regional',
       'orden_direccion_regional',
       'cod_ah',
       'factor_altura',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'manzana',
       'num_predio',
       'cod_destino',
       'destino',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'piso_maximo',
       'factor_exencion',
       'cod_exencion',
       'tasa_menor_anterior',
       'tasa_mayor_anterior',
       'tasa_menor',
       'tasa_mayor',
       'avaluo_terreno_anterior',
       'avaluo_construccion_anterior',
       'avaluo_total_anterior',
       'avaluo_exento_anterior',
       'avaluo_afecto_anterior',
       'afecto_anterior',
       'avaluo_exento_comuna_anterior',
       'avaluo_exento_factor_anterior',
       'avaluo_exento_partes_anterior',
       'avaluo_exento_habita_anterior',
       'avaluo_exento_anterior_ajustado',
       'avaluo_terreno',
       'avaluo_construccion',
       'avaluo_global',
       'factor_avaluo_global',
       'avaluo_partes',
       'avaluo_bienes_comunes',
       'avaluo_total',
       'avaluo_exento_comuna',
       'avaluo_exento_factor',
       'avaluo_exento_partes',
       'avaluo_exento_habitacional',
       'avaluo_exento',
       'hay_reavaluo',
       'hay_sobretasa',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_benef_alza_gradual',
       'cuota1',
       'cuota2',
       'rol_bc',
       'factor_prorrateo_bc',
       'avaluo_bc',
       'avaluo_bc_prorrateado',
       'tiene_bien_comun'

 union all

select pro.id,
       cast(pro.simulacion as signed) as simulacion,
       0 as simulado,
       concat(sp.cod_comuna, sp.manzana, sp.num_predio) as rol_actual,
       sp.rol as rol_cnp,
       sp.eac_base,
       sp.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       coalesce(sp.cod_ah, ''),
       coalesce(sp.factor_altura, ''),
       coalesce(sp.cod_excepcion, ''),
       coalesce(concat(sp.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')), '') as excepcion,
       coalesce(sp.factor_excepcion, ''),
       coalesce(sp.manzana, ''),
       coalesce(sp.num_predio, ''),
       coalesce(sp.cod_destino, ''),
       coalesce(d.descripcion, '') destino,
       coalesce(sp.superficie, ''),
       coalesce(sp.ano_vigencia_desde, ''),
       coalesce(sp.ano_vigencia_hasta, ''),
       coalesce(sp.piso_maximo, ''),
       coalesce(sp.factor_exencion, ''),
       coalesce(sp.cod_exencion, ''),
       coalesce(sp.tasa_menor_anterior, ''),
       coalesce(sp.tasa_mayor_anterior, ''),
       coalesce(sp.tasa_menor, ''),
       coalesce(sp.tasa_mayor, ''),
       0 as avaluo_terreno_anterior,
       0 as avaluo_construccion_anterior,
       0 as avaluo_total_anterior,
       0 as avaluo_exento_anterior,
       0 as avaluo_afecto_anterior,
       0 as afecto_anterior,
       0 as avaluo_exento_comuna_anterior,
       0 as avaluo_exento_factor_anterior,
       0 as avaluo_exento_partes_anterior,
       0 as avaluo_exento_habita_anterior,
       0 as avaluo_exento_anterior_ajustado,
       coalesce(e.factor_actualizacion * sp.avaluo_terreno, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_construccion, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_global, ''),
       coalesce(e.factor_actualizacion * sp.factor_avaluo_global, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_partes, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_bienes_comunes, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_total, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_exento_comuna, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_exento_factor, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_exento_partes, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_exento_habitacional, ''),
       coalesce(e.factor_actualizacion * sp.avaluo_exento, ''),
       0 as hay_reavaluo,
       0 as hay_sobretasa,
       0 as cuota_comparacion,
       0 as cuota_base,
       0 as cuota_sin_benef_alza_gradual,
       coalesce(round(e.factor_actualizacion * sc.cuota_anterior), ''),
       coalesce(round(e.factor_actualizacion * sc.cuota_anterior), ''),
       '' as rol_bc,
       '' as factor_prorrateo_bc,
       0 as avaluo_bc,
       0 as avaluo_bc_prorrateado,
       coalesce(sp.tiene_bien_comun, '')

  from proceso_export exp
  join proceso pro
        on pro.id = exp.id_proceso
  join eac on eac.eac = s.eac
  join predio ssp 
        on ssp.id_proceso = pro.id
       and ssp.ano_vigencia_desde < eac.ano
  join predio sp 
        on sp.id_proceso = pro.id_catastro
       and sp.rol = ssp.rol
  left join eac_base e 
        on e.id_proceso = pro.id 
       and e.eac_base = sp.eac_base
  left join comuna c 
        on c.cod_comuna = sp.cod_comuna
  left join direccion_regional dr 
        on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d 
        on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce 
        on ce.cod_excepcion = sp.cod_excepcion
  left join contribucion sc 
        on sc.id_proceso = pro.id 
       and sc.rol = sp.rol 

 union all

select s.id,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       concat(sp.cod_comuna, sp.manzana, sp.num_predio) as rol_actual,
       sp.rol as rol_cnp,
       sp.eac_base,
       sp.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       coalesce(sp.cod_ah, ''),
       coalesce(sp.factor_altura, ''),
       coalesce(sp.cod_excepcion, ''),
       coalesce(concat(sp.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')), '') as excepcion,
       coalesce(sp.factor_excepcion, ''),
       coalesce(sp.manzana, ''),
       coalesce(sp.num_predio, ''),
       coalesce(sp.cod_destino, ''),
       coalesce(d.descripcion, '') destino,
       coalesce(sp.superficie, ''),
       coalesce(sp.ano_vigencia_desde, ''),
       coalesce(sp.ano_vigencia_hasta, ''),
       coalesce(sp.piso_maximo, ''),
       coalesce(sp.factor_exencion, ''),
       coalesce(sp.cod_exencion, ''),
       coalesce(sp.tasa_menor_anterior, ''),
       coalesce(sp.tasa_mayor_anterior, ''),
       coalesce(sp.tasa_menor, ''),
       coalesce(sp.tasa_mayor, ''),
       coalesce(sp.avaluo_terreno_anterior, ''),
       coalesce(sp.avaluo_construccion_anterior, ''),
       coalesce(sp.avaluo_total_anterior, ''),
       coalesce(sp.avaluo_exento_anterior, ''),
       coalesce(sp.avaluo_total_anterior - sp.avaluo_exento_anterior, '') avaluo_afecto_anterior,
       coalesce(case when sp.avaluo_total_anterior > sp.avaluo_exento_anterior then 1 else 0 end, '') as afecto_anterior,
       0 as avaluo_exento_comuna_anterior,
       0 as avaluo_exento_factor_anterior,
       0 as avaluo_exento_partes_anterior,
       0 as avaluo_exento_habita_anterior,
       0 as avaluo_exento_anterior_ajustado,
       coalesce(sp.avaluo_terreno, ''),
       coalesce(sp.avaluo_construccion, ''),
       coalesce(sp.avaluo_global, ''),
       coalesce(sp.factor_avaluo_global, ''),
       coalesce(sp.avaluo_partes, ''),
       coalesce(sp.avaluo_bienes_comunes, ''),
       coalesce(sp.avaluo_total, ''),
       coalesce(sp.avaluo_exento_comuna, ''),
       coalesce(sp.avaluo_exento_factor, ''),
       coalesce(sp.avaluo_exento_partes, ''),
       coalesce(sp.avaluo_exento_habitacional, ''),
       coalesce(sp.avaluo_exento, ''),
       coalesce(sp.hay_reavaluo, ''),
       coalesce(sp.hay_sobretasa, ''),
       coalesce(sc.cuota_comparacion, ''),
       coalesce(sp.cuota_base, ''),
       coalesce(sc.cuota_sin_benef_alza_gradual, ''),
       coalesce(sc.cuota1, ''),
       coalesce(sc.cuota2, ''),
       coalesce(sp.rol_bc, ''),
       coalesce(sp.factor_prorrateo_bc, ''),
       coalesce(sp.avaluo_bc, ''),
       coalesce(sp.avaluo_bc_prorrateado, ''),
       coalesce(sp.tiene_bien_comun, '')

  from proceso_export exp
  join proceso s
        on s.id = exp.id_proceso
  join eac on eac.eac = s.eac
  join predio sp 
        on sp.id_proceso = s.id
       and sp.ano_vigencia_desde < eac.ano
  join eac_base e on e.id_proceso = s.id and e.eac_base = sp.eac_base
  left join comuna c on c.cod_comuna = sp.cod_comuna
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
  left join contribucion sc on sc.id_proceso = s.id and sc.rol = sp.rol 

 -- order by 3, 5

  into outfile 'export/predios.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
