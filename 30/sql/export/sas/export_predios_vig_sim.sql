-- TODO: obtener bienes comunes, 
--       por ahora paso de eso dado que no hay bc en avaluo agricola
-- TODO: obtener AH desde lineas, 
--       por ahora paso de eso dado que no hay AH en avaluo agricola

select 'id_proceso',
       'simulacion',
       'simulado',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'tipo_sne',
       'comuna',
       'direccion_regional',
       'orden_direccion_regional',
       'cod_ah',

       'manzana',
       'destino',
       'cod_ubicacion',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'vigencia_futura',
       'piso_maximo',
       'factor_exencion',
       'cod_exencion',

       'tipo_avaluo',    -- 'C' (construccion), 'E' (exento), 'G' (global), 'T' (terreno)
       'avaluo',         -- construccion, exento, global, terreno
       'avaluo_construccion_patronal',
       'avaluo_construccion_no_patronal',
       'factor_avaluo_global',
       
       -- 'avaluo_terreno',
       -- 'avaluo_construccion_patronal',
       -- 'avaluo_construccion_no_patronal',       
       -- 'avaluo_construccion',
       -- 'avaluo_global',
       -- 'factor_avaluo_global',
       -- 'avaluo_partes',
       -- 'avaluo_bienes_comunes',
       -- 'avaluo_total',
       -- 'avaluo_exento',

       'ipc_hasta_eac'

 union all

-- vigente, construccion
select s.id,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pe.cod_ah, '') cod_ah,       

       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       -- coalesce(p.factor_exencion, ''),
       -- coalesce(p.cod_exencion, ''),
       '' as factor_exencion,
       '' as cod_exencion,

       'C' as tipo_avaluo,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_construccion, 0) else 0 end as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,

       /*
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_terreno, 0) else 0 end,       
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_construccion, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_global, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(eac_base.factor_avaluo_global, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento, 0) else 0 end,
       */

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       -- and p.ano_vigencia_desde < eac.ano
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  
  -- join con p.cod_excepcion, para evitar los null de p.cod_excepcion
  -- (la informacion solo es usada en filtros, asi que no hay problema)
  left join av30_general.caso_excepcional cex 
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 union all

-- vigente, terreno
select s.id,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pe.cod_ah, '') cod_ah,       

       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       -- coalesce(p.factor_exencion, ''),
       -- coalesce(p.cod_exencion, ''),
       '' as factor_exencion,
       '' as cod_exencion,

       'T' as tipo_avaluo,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_terreno, 0) else 0 end as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       -- and p.ano_vigencia_desde < eac.ano
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  
  -- join con p.cod_excepcion, para evitar los null de p.cod_excepcion
  -- (la informacion solo es usada en filtros, asi que no hay problema)
  left join av30_general.caso_excepcional cex 
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 union all

-- vigente, global
select s.id,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pe.cod_ah, '') cod_ah,       

       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       -- coalesce(p.factor_exencion, ''),
       -- coalesce(p.cod_exencion, ''),
       '' as factor_exencion,
       '' as cod_exencion,

       'G' as tipo_avaluo,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_global, 0) else 0 end as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(eac_base.factor_avaluo_global, 0) else 0 end as factor_avaluo_global,

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       -- and p.ano_vigencia_desde < eac.ano
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  
  -- join con p.cod_excepcion, para evitar los null de p.cod_excepcion
  -- (la informacion solo es usada en filtros, asi que no hay problema)
  left join av30_general.caso_excepcional cex 
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 union all

-- vigente, exento
select s.id,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pe.cod_ah, '') cod_ah,       

       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       -- coalesce(p.factor_exencion, ''),
       -- coalesce(p.cod_exencion, ''),
       '' as factor_exencion,
       '' as cod_exencion,

       'E' as tipo_avaluo,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento, 0) else 0 end as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       -- and p.ano_vigencia_desde < eac.ano
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  
  -- join con p.cod_excepcion, para evitar los null de p.cod_excepcion
  -- (la informacion solo es usada en filtros, asi que no hay problema)
  left join av30_general.caso_excepcional cex 
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 union all

-- simulado, construccion
select s.id,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pse.cod_ah, '') cod_ah,

       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),

       'C' as tipo_avaluo,
       coalesce(a.avaluo_construccion, ''),
       coalesce(al.avaluo_construccion_patronal, ''),
       coalesce(al.avaluo_construccion_no_patronal, ''),
       0 as factor_avaluo_global,

       /*
       coalesce(a.avaluo_terreno, ''),
       coalesce(al.avaluo_construccion_patronal, ''),
       coalesce(al.avaluo_construccion_no_patronal, ''),
       coalesce(a.avaluo_construccion, ''),
       coalesce(a.avaluo_global, ''),
       coalesce(a.factor_avaluo_global, ''),
       coalesce(a.avaluo_partes, ''),
       coalesce(a.avaluo_bienes_comunes, ''),
       coalesce(a.avaluo, ''),
       coalesce(e.avaluo_exento, ''),
       */

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = ps.id_proceso
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1

  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 union all

-- simulado, terreno
select s.id,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pse.cod_ah, '') cod_ah,

       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),

       'T' as tipo_avaluo,
       coalesce(a.avaluo_terreno, ''),
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = ps.id_proceso
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1

  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 union all

-- simulado, global
select s.id,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pse.cod_ah, '') cod_ah,

       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),

       'G' as tipo_avaluo,
       coalesce(a.avaluo_global, ''),
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       coalesce(a.factor_avaluo_global, ''),

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = ps.id_proceso
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1

  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 union all

-- simulado, exento
select s.id,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(pse.cod_ah, '') cod_ah,

       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),

       'E' as tipo_avaluo,
       coalesce(e.avaluo_exento, ''),
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,

       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = ps.id_proceso
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1

  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = pe.cod_excepcion

  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda

 -- order by 1, 3, 5)

  into outfile 'export/sas/predios_vig_sim.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
