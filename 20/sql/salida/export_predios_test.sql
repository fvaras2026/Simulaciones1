use avaluo20;

select 'id_simulacion',
       'simulacion',
       'tiempo',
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
       'avaluo_afecto',
       'afecto',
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

select s.id,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       'simulado' as tiempo,
       concat(sp.cod_comuna, sp.manzana, sp.num_predio) as rol_actual,
       sp.rol as rol_cnp,
       sp.eac_base,
       sp.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       sp.cod_ah,
       sp.factor_altura,
       sp.cod_excepcion,
       concat(sp.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       sp.factor_excepcion,
       sp.manzana,
       sp.num_predio,
       sp.cod_destino,
       d.descripcion destino,
       sp.superficie,
       sp.ano_vigencia_desde,
       sp.ano_vigencia_hasta,
       sp.piso_maximo,
       sp.factor_exencion,
       sp.cod_exencion,
       sa.tasa_menor,
       sa.tasa_mayor,
       s.tasa_menor,
       s.tasa_mayor,
       sp.avaluo_terreno_anterior,
       sp.avaluo_construccion_anterior,
       sp.avaluo_total_anterior,
       sp.avaluo_exento_anterior,
       sp.avaluo_total_anterior - sp.avaluo_exento_anterior avaluo_afecto_anterior,
       case when sp.avaluo_total_anterior > sp.avaluo_exento_anterior then 1 else 0 end as afecto_anterior,
       0 as avaluo_exento_comuna_anterior,
       0 as avaluo_exento_factor_anterior,
       0 as avaluo_exento_partes_anterior,
       0 as avaluo_exento_habita_anterior,
       0 as avaluo_exento_anterior_ajustado,
       sp.avaluo_terreno,
       sp.avaluo_construccion,
       sp.avaluo_global,
       sp.factor_avaluo_global,
       sp.avaluo_partes,
       sp.avaluo_bienes_comunes,
       sp.avaluo_total,
       sp.avaluo_exento_comuna,
       sp.avaluo_exento_factor,
       sp.avaluo_exento_partes,
       sp.avaluo_exento_habitacional,
       sp.avaluo_exento,
       sp.avaluo_afecto,
       sp.afecto,
       sp.hay_reavaluo,
       sp.hay_sobretasa,
       sc.cuota_comparacion,
       sp.cuota_base,
       sc.cuota_sin_benef_alza_gradual,
       sc.cuota1,
       sc.cuota2,
       sp.rol_bc,
       sp.factor_prorrateo_bc,
       sp.avaluo_bc,
       sp.avaluo_bc_prorrateado,
       sp.tiene_bien_comun

  from simulacion_actual sac
  join simulacion s
        on s.id = sac.id_simulacion_20
  join eac on eac.eac = s.eac
  join predio sp 
        on sp.id_simulacion = s.id
       and sp.cod_comuna in ('01201',   -- Iquique
                             '01211',   -- Alto Hospicio
                             '03201',   -- Copiapo
                             '05301',   -- Valparaiso
                             '14505')   -- Padre Hurtado
       and sp.ano_vigencia_desde < eac.ano
  join eac_base e on e.eac_base = sp.eac_base
  left join simulacion sa on sa.eac = sp.eac_base and sa.es_final = 1
  left join comuna c on c.cod_comuna = sp.cod_comuna
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
  left join contribucion sc on sc.id_simulacion = s.id and sc.rol = sp.rol 

 union all

select ss.id,
       concat(ss.origen, lpad(ss.simulacion, 3, '0')) as simulacion,
       'actual' as tiempo,
       concat(sp.cod_comuna, sp.manzana, sp.num_predio) as rol_actual,
       sp.rol as rol_cnp,
       sp.eac_base,
       sp.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       sp.cod_ah,
       sp.factor_altura,
       sp.cod_excepcion,
       concat(sp.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       sp.factor_excepcion,
       sp.manzana,
       sp.num_predio,
       sp.cod_destino,
       d.descripcion destino,
       sp.superficie,
       sp.ano_vigencia_desde,
       sp.ano_vigencia_hasta,
       sp.piso_maximo,
       sp.factor_exencion,
       sp.cod_exencion,
       sa.tasa_menor,
       sa.tasa_mayor,
       s.tasa_menor,
       s.tasa_mayor,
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
       e.factor_actualizacion * sp.avaluo_terreno,
       e.factor_actualizacion * sp.avaluo_construccion,
       e.factor_actualizacion * sp.avaluo_global,
       e.factor_actualizacion * sp.factor_avaluo_global,
       e.factor_actualizacion * sp.avaluo_partes,
       e.factor_actualizacion * sp.avaluo_bienes_comunes,
       e.factor_actualizacion * sp.avaluo_total,
       e.factor_actualizacion * sp.avaluo_exento_comuna,
       e.factor_actualizacion * sp.avaluo_exento_factor,
       e.factor_actualizacion * sp.avaluo_exento_partes,
       e.factor_actualizacion * sp.avaluo_exento_habitacional,
       e.factor_actualizacion * sp.avaluo_exento,
       e.factor_actualizacion * (sp.avaluo_total - sp.avaluo_exento) as avaluo_afecto,
       case when sp.avaluo_total > sp.avaluo_exento then 1 else 0 end as afecto,
       0 as hay_reavaluo,
       0 as hay_sobretasa,
       0 as cuota_comparacion,
       0 as cuota_base,
       0 as cuota_sin_benef_alza_gradual,
       round(e.factor_actualizacion * sc.cuota_anterior),
       round(e.factor_actualizacion * sc.cuota_anterior),
       null as rol_bc,
       0 as factor_prorrateo_bc,
       0 as avaluo_bc,
       0 as avaluo_bc_prorrateado,
       sp.tiene_bien_comun

  from simulacion_actual sac
  join simulacion ss
        on ss.id = sac.id_simulacion_20
  join simulacion s
        on s.simulacion = ss.simulacion_catastro
       and s.origen = 'C'
  join eac on eac.eac = s.eac
  join predio sp 
        on sp.id_simulacion = s.id
       and sp.cod_comuna in ('01201',   -- Iquique
                             '01211',   -- Alto Hospicio
                             '03201',   -- Copiapo
                             '05301',   -- Valparaiso
                             '14505')   -- Padre Hurtado
       and sp.ano_vigencia_desde < eac.ano
  left join eac_base e on e.eac_base = sp.eac_base
  left join simulacion sa on sa.eac = sp.eac_base and sa.es_final = 1
  left join comuna c on c.cod_comuna = sp.cod_comuna
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
  left join contribucion sc on sc.id_simulacion = ss.id and sc.rol = sp.rol 
 -- order by 3, 5
  into outfile 'export/predios_test_20.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
