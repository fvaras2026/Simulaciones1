select 'id_proceso',
       'simulacion',
       'simulado',
       'rol',
       'rol_cnp',
       'tipo_predio',
       'vigencia_futura',
       'tiene_bien_comun',
       'tipo',
       'num_linea',
       'ano_construccion',
       'cod_comuna',
       'comuna',
       'cod_direccion_regional',
       'direccion_regional',
       'cod_ah_anterior',
       'cod_ah',
       'superficie_maxima_ah',
       'manzana',
       'num_predio',       
       'cod_destino_predio',
       'destino_predio',
       'cod_destino',
       'destino',
       'cod_clase',
       'clase',
       'calidad',
       'superficie',
       'numero_piso',
       'frente_anterior',
       'frente',
       'fondo',
       'factor_frente_fondo_anterior',
       'factor_superficie_anterior',
       'cod_excepcion_anterior',
       'excepcion_anterior',
       'factor_excepcion_anterior',
       'factor_altura_anterior',
       'factor_comuna_ah_anterior',
       'factor_guia_terreno_anterior',
       'factor_corrector_terreno_anterior',
       'factor_depreciacion_anterior',
       'factor_guia_comercial_anterior',
       'factor_corrector_comercial_anterior',
       'factor_comunal_anterior',
       'factor_otros_anterior',
       'cod_condicion_anterior',
       'factor_condicion_anterior',
       'factor_terreno_utilizado_anterior',

       'factor_frente_fondo',
       'factor_superficie',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'factor_altura',
       'factor_comuna_ah',
       'factor_guia_terreno',
       'factor_corrector_terreno',
       'factor_depreciacion',
       'factor_guia_comercial',
       'factor_corrector_comercial',
       'factor_comunal',
       'factor_otros',
       'cod_condicion',
       'factor_condicion',
       'factor_terreno_utilizado',

       'avaluo_anterior',
       'factor_actualizacion_anterior',
       'valor_unitario',
       'avaluo',
       'factor_actualizacion'

 union all
 
select pro.id,
       cast(pro.simulacion as signed) as simulacion,
       0 as simulado,
       pre.rol_actual as rol,
       pre.rol as rol_cnp,
       pre.tipo,
       case when pre.ano_vigencia_desde < eac.ano then 0 else 1 end vigencia_futura,
       coalesce(pre.tiene_bien_comun, ''),

       lic.tipo,
       lic.num_linea,
       lic.ano_construccion,
       lic.cod_comuna,
       cmn.nombre_comuna as comuna,
       dre.cod_direccion_regional,
       dre.nombre_direccion_regional as direccion_regional,
       coalesce(lic.cod_ah, '') cod_ah_anterior,
       coalesce(lic.cod_ah, '') cod_ah,
       coalesce(aho.superficie_maxima, ''),
       lic.manzana,
       lic.num_predio,
       coalesce(prc.cod_destino, '') as cod_destino_predio,
       coalesce(dep.descripcion, '') as destino_predio,
       coalesce(lic.cod_destino, '') as cod_destino_linea,
       coalesce(del.descripcion, '') as destino_linea,
       coalesce(lic.cod_clase, ''),
       coalesce(cls.descripcion, '') as clase,
       coalesce(lic.calidad, ''),
       coalesce(lic.superficie, ''),
       coalesce(lic.numero_piso, ''),
       coalesce(lic.frente, '') frente_anterior,
       coalesce(lic.frente, '') frente,
       coalesce(lic.fondo, ''),
               
       -- los datos siguientes se usan en filtros, los datos estan replicados en simulado = {0,1}

       -- factores lineas terreno anterior
       coalesce(lic.factor_frente_fondo, ''),
       coalesce(lic.factor_superficie, ''),
       coalesce(lic.cod_excepcion, ''),
       coalesce(concat(lic.cod_excepcion, ' - ', coalesce(cec.descripcion, ' ')), '') as excepcion_anterior,
       coalesce(lic.factor_excepcion, ''),
       coalesce(lic.factor_altura, ''),
       coalesce(lic.factor_comuna_ah, ''),
       coalesce(lic.factor_guia_terreno, ''),
       coalesce(lic.factor_corrector_terreno, ''),

       -- factores lineas construccion anterior
       coalesce(lic.factor_depreciacion, ''),
       coalesce(lic.factor_guia_comercial, ''),
       coalesce(lic.factor_corrector_comercial, ''),
       coalesce(lic.factor_comunal, ''),
       coalesce(lic.factor_otros, ''),
       coalesce(lic.cod_condicion, ''),
       coalesce(lic.factor_condicion, ''),
       coalesce(lic.factor_terreno_utilizado, ''),

       -- factores lineas terreno
       coalesce(lin.factor_frente_fondo, ''),
       coalesce(lin.factor_superficie, ''),
       coalesce(lin.cod_excepcion, ''),
       coalesce(concat(lin.cod_excepcion, ' - ', coalesce(cex.descripcion, ' ')), '') as excepcion,
       coalesce(lin.factor_excepcion, ''),
       coalesce(lin.factor_altura, ''),
       coalesce(lin.factor_comuna_ah, ''),
       coalesce(lin.factor_guia_terreno, ''),
       coalesce(lin.factor_corrector_terreno, ''),

       -- factores lineas construccion
       coalesce(lin.factor_depreciacion, ''),
       coalesce(lin.factor_guia_comercial, ''),
       coalesce(lin.factor_corrector_comercial, ''),
       coalesce(lin.factor_comunal, ''),
       coalesce(lin.factor_otros, ''),
       coalesce(lin.cod_condicion, ''),
       coalesce(lin.factor_condicion, ''),
       coalesce(lin.factor_terreno_utilizado, ''),

       0 as avaluo_anterior,
       0 as factor_actualizacion_anterior,
       0 as valor_unitario,
       coalesce(lic.avaluo, ''),
       coalesce(cam.factor_actualizacion, '')

  from avaluo20.proceso_export exp
  join avaluo20.proceso pro
        on pro.id = exp.id_proceso
  join avaluo20.eac eac
        on eac.eac = pro.eac
  join avaluo20.predio pre
        on pre.id_proceso = coalesce(pro.id_proceso_avaluo, pro.id)
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.linea lin 
        on lin.id_proceso = pre.id_proceso
       and lin.rol = pre.rol
  join avaluo20.predio prc
        on prc.id_proceso = pro.id_catastro
       and prc.rol = pre.rol
  join avaluo20.linea lic
        on lic.id_proceso = pro.id_catastro 
       and lic.rol = lin.rol 
       and lic.tipo = lin.tipo 
       and lic.num_linea = lin.num_linea
  join avaluo20.eac eab -- eac base (origen)
        on eab.eac = lic.eac_base
  join avaluo20.comuna cmn
        on cmn.cod_comuna = lic.cod_comuna
  join avaluo20.direccion_regional dre
        on dre.cod_direccion_regional = cmn.cod_direccion_regional

  left join avaluo20.caso_excepcional cec
        on cec.cod_excepcion = lic.cod_excepcion  
  -- join con lin.cod_excepcion, para evitar los null de lic.cod_excepcion
  -- (la informacion solo es usada en filtros, asi que no hay problema)
  left join avaluo20.caso_excepcional cex 
        on cex.cod_excepcion = lin.cod_excepcion
  
  left join avaluo20.area_homogenea aho 
        on aho.id_proceso = pro.id
       and aho.cod_comuna = lic.cod_comuna
       and aho.cod_ah = lic.cod_ah
  left join avaluo20.destino dep 
        on dep.cod_destino = prc.cod_destino
  left join avaluo20.destino del 
        on del.cod_destino = lic.cod_destino
  left join avaluo20.clase cls -- ojo, deberia buscarse la clase en el catastro, no en la simulacion (pero no he cargado parametros del catastro!)
        on cls.id_proceso = pro.id 
       and cls.cod_clase = lic.cod_clase 
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac base
        on cam.moneda1 = eab.moneda
       and cam.moneda2 = pro.moneda

 -- where pre.cod_comuna = '01211' -- Alto Hospicio

 union all

select pro.id,
       cast(pro.simulacion as signed) as simulacion,
       1 as simulado,
       pre.rol_actual as rol,
       pre.rol as rol_cnp,
       pre.tipo,
       case when pre.ano_vigencia_desde < eac.ano then 0 else 1 end vigencia_futura,
       coalesce(pre.tiene_bien_comun, ''),

       lin.tipo,
       lin.num_linea,
       lin.ano_construccion,
       lin.cod_comuna,
       cmn.nombre_comuna as comuna,
       dre.cod_direccion_regional,
       dre.nombre_direccion_regional as direccion_regional,
       coalesce(lic.cod_ah, '') cod_ah_anterior,
       coalesce(lin.cod_ah, '') cod_ah,
       coalesce(aho.superficie_maxima, ''),
       lin.manzana,
       lin.num_predio,
       coalesce(pre.cod_destino, '') as cod_destino_predio,
       coalesce(dep.descripcion, '') as destino_predio,
       coalesce(lin.cod_destino, '') as cod_destino_linea,
       coalesce(del.descripcion, '') as destino_linea,
       coalesce(lin.cod_clase, ''),
       coalesce(cls.descripcion, '') as clase,
       coalesce(lin.calidad, ''),
       coalesce(lin.superficie, ''),
       coalesce(lin.numero_piso, ''),
       coalesce(lic.frente, '') frente_anterior,
       coalesce(lin.frente, '') frente,
       coalesce(lin.fondo, ''),
               
       -- factores lineas terreno anterior
       coalesce(lic.factor_frente_fondo, ''),
       coalesce(lic.factor_superficie, ''),
       coalesce(lic.cod_excepcion, ''),
       coalesce(concat(lic.cod_excepcion, ' - ', coalesce(cec.descripcion, ' ')), '') as excepcion_anterior,
       coalesce(lic.factor_excepcion, ''),
       coalesce(lic.factor_altura, ''),
       coalesce(lic.factor_comuna_ah, ''),
       coalesce(lic.factor_guia_terreno, ''),
       coalesce(lic.factor_corrector_terreno, ''),

       -- factores lineas construccion anterior
       coalesce(lic.factor_depreciacion, ''),
       coalesce(lic.factor_guia_comercial, ''),
       coalesce(lic.factor_corrector_comercial, ''),
       coalesce(lic.factor_comunal, ''),
       coalesce(lic.factor_otros, ''),
       coalesce(lic.cod_condicion, ''),
       coalesce(lic.factor_condicion, ''),
       coalesce(lic.factor_terreno_utilizado, ''),

       -- factores lineas terreno
       coalesce(lin.factor_frente_fondo, ''),
       coalesce(lin.factor_superficie, ''),
       coalesce(lin.cod_excepcion, ''),
       coalesce(concat(lin.cod_excepcion, ' - ', coalesce(cex.descripcion, ' ')), '') as excepcion,
       coalesce(lin.factor_excepcion, ''),
       coalesce(lin.factor_altura, ''),
       coalesce(lin.factor_comuna_ah, ''),
       coalesce(lin.factor_guia_terreno, ''),
       coalesce(lin.factor_corrector_terreno, ''),

       -- factores lineas construccion
       coalesce(lin.factor_depreciacion, ''),
       coalesce(lin.factor_guia_comercial, ''),
       coalesce(lin.factor_corrector_comercial, ''),
       coalesce(lin.factor_comunal, ''),
       coalesce(lin.factor_otros, ''),
       coalesce(lin.cod_condicion, ''),
       coalesce(lin.factor_condicion, ''),
       coalesce(lin.factor_terreno_utilizado, ''),

       coalesce(lic.avaluo, '') as avaluo_anterior,
       coalesce(cma.factor_actualizacion, '') as factor_actualizacion_anterior,
       coalesce(lin.valor_unitario, ''),
       coalesce(lin.avaluo, ''),
       coalesce(cms.factor_actualizacion, '')

  from avaluo20.proceso_export exp
  join avaluo20.proceso pro
        on pro.id = exp.id_proceso
  join avaluo20.eac eac 
        on eac.eac = pro.eac
  join avaluo20.predio pre
        on pre.id_proceso = coalesce(pro.id_proceso_avaluo, pro.id)
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.linea lin 
        on lin.id_proceso = pre.id_proceso
       and lin.rol = pre.rol

  -- join avaluo20.eac eas -- eac simulado
  --       on eas.eac = lin.eac_base
  left join avaluo20.linea lic
        on lic.id_proceso = pro.id_catastro 
       and lic.rol = lin.rol 
       and lic.tipo = lin.tipo 
       and lic.num_linea = lin.num_linea
  join avaluo20.eac eaa -- eac anterior
        on eaa.eac = lic.eac_base
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = lin.cod_comuna
  left join avaluo20.direccion_regional dre
        on dre.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.caso_excepcional cec
        on cec.cod_excepcion = lic.cod_excepcion  
  left join avaluo20.caso_excepcional cex 
        on cex.cod_excepcion = lin.cod_excepcion  
  left join avaluo20.area_homogenea aho -- deberia ser el area homogenea del catastro!
        on aho.id_proceso = pro.id
       and aho.cod_comuna = pre.cod_comuna 
       and aho.cod_ah = lic.cod_ah
  left join avaluo20.destino dep 
        on dep.cod_destino = pre.cod_destino
  left join avaluo20.destino del 
        on del.cod_destino = lin.cod_destino
  left join avaluo20.clase cls -- deberia ser la clase del catastro
        on cls.id_proceso = pro.id
       and cls.cod_clase = lin.cod_clase
  left join avaluo20.cambio_moneda cma -- cambio moneda anterior
        on cma.moneda1 = eaa.moneda
       and cma.moneda2 = pro.moneda
  left join avaluo20.cambio_moneda cms -- cambio moneda simulado
        -- on cms.moneda1 = eas.moneda
        on cms.moneda1 = eac.moneda
       and cms.moneda2 = pro.moneda

 -- where pre.cod_comuna = '01211' -- Alto Hospicio

  into outfile 'export/lineas.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
