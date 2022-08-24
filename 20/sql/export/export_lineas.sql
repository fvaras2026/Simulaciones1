select 'id_proceso',
       'simulacion',
       'simulado',
       'rol',
       'rol_cnp',
       'tipo',
       'num_linea',
       'ano_construccion',
       'cod_comuna',
       'comuna',
       'cod_direccion_regional',
       'direccion_regional',
       'cod_ah',
       'superficie_maxima_ah',
       'cod_destino_predio',
       'destino_predio',
       'cod_destino',
       'destino',
       'cod_clase',
       'clase',
       'calidad',
       'superficie',
       'numero_piso',
       'frente',
       'fondo',
       'factor_frente_fondo',
       'factor_superficie',
       'cod_excepcion',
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
       'valor_unitario',
       'avaluo_anterior',
       'avaluo'

 union all
 
select pro.id,
       cast(pro.simulacion as signed) as simulacion,
       0 as simulado,
       pre.rol_actual as rol,
       pre.rol as rol_cnp,

       lin.tipo,
       lin.num_linea,
       lin.ano_construccion,
       lin.cod_comuna,
       cmn.nombre_comuna as comuna,
       dre.cod_direccion_regional,
       dre.nombre_direccion_regional as direccion_regional,
       coalesce(lin.cod_ah, ''),
       coalesce(aho.superficie_maxima, ''),
       coalesce(pre.cod_destino, '') as cod_destino_predio,
       coalesce(dep.descripcion, '') as destino_predio,
       coalesce(lin.cod_destino, '') as cod_destino_linea,
       coalesce(del.descripcion, '') as destino_linea,
       coalesce(lin.cod_clase, ''),
       coalesce(cls.descripcion, '') as clase,
       coalesce(lin.calidad, ''),
       coalesce(lin.superficie, ''),
       coalesce(lin.numero_piso, ''),
       coalesce(lin.frente, ''),
       coalesce(lin.fondo, ''),
               
       coalesce(lin.factor_frente_fondo, ''),
       coalesce(lin.factor_superficie, ''),
       coalesce(lin.cod_excepcion, ''),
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

       0 as valor_unitario,
       0 as avaluo_anterior,
       eab.factor_actualizacion * lin.avaluo as avaluo

  from avaluo20.proceso_export exp
  join avaluo20.proceso pro
        on pro.id = exp.id_proceso
  join avaluo20.eac eac
        on eac.eac = pro.eac
  join avaluo20.predio pre 
        on pre.id_proceso = pro.id_catastro
       and pre.ano_vigencia_desde < eac.ano
  join avaluo20.linea lin 
        on lin.id_proceso = pro.id_catastro 
       and lin.rol = pre.rol 
  join avaluo20.eac_base eab 
        on eab.id_proceso = pro.id
       and eab.eac_base = lin.eac_base
       and eab.eac = pro.eac
  join comuna cmn
        on cmn.cod_comuna = lin.cod_comuna
  join direccion_regional dre
        on dre.cod_direccion_regional = cmn.cod_direccion_regional
  left join area_homogenea aho 
        on aho.id_proceso = pro.id
       and aho.cod_comuna = lin.cod_comuna
       and aho.cod_ah = lin.cod_ah
  left join destino dep 
        on dep.cod_destino = pre.cod_destino
  left join destino del 
        on del.cod_destino = lin.cod_destino
  left join clase cls -- ojo, deberia buscarse la clase en el catastro, no en la simulacion (pero no he cargado parametros del catastro!)
        on cls.id_proceso = pro.id 
       and cls.cod_clase = lin.cod_clase 

 -- where pre.cod_comuna = '01211' -- Alto Hospicio

 union all

select pro.id,
       cast(pro.simulacion as signed) as simulacion,
       1 as simulado,
       pre.rol_actual as rol,
       pre.rol as rol_cnp,

       lin.tipo,
       lin.num_linea,
       lin.ano_construccion,
       lin.cod_comuna,
       cmn.nombre_comuna as comuna,
       dre.cod_direccion_regional,
       dre.nombre_direccion_regional as direccion_regional,
       coalesce(lin.cod_ah, ''),
       coalesce(aho.superficie_maxima, ''),
       coalesce(pre.cod_destino, '') as cod_destino_predio,
       coalesce(dep.descripcion, '') as destino_predio,
       coalesce(lin.cod_destino, '') as cod_destino_linea,
       coalesce(del.descripcion, '') as destino_linea,
       coalesce(lin.cod_clase, ''),
       coalesce(cls.descripcion, '') as clase,
       coalesce(lin.calidad, ''),
       coalesce(lin.superficie, ''),
       coalesce(lin.numero_piso, ''),
       coalesce(lin.frente, ''),
       coalesce(lin.fondo, ''),
               
       coalesce(lin.factor_frente_fondo, ''),
       coalesce(lin.factor_superficie, ''),
       coalesce(lin.cod_excepcion, ''),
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

       coalesce(lin.valor_unitario, ''),
       coalesce(eab.factor_actualizacion * lin.avaluo, '') as avaluo_anterior,
       coalesce(lin.avaluo, '')
               
  from avaluo20.proceso_export exp
  join avaluo20.proceso pro
        on pro.id = exp.id_proceso
  join avaluo20.eac eac 
        on eac.eac = pro.eac
  join avaluo20.predio pre
        on pre.id_proceso = pro.id
       and pre.ano_vigencia_desde < eac.ano
  join avaluo20.linea lin 
        on lin.id_proceso = pro.id
       and lin.rol = pre.rol
  left join avaluo20.linea lic
        on lic.id_proceso = pro.id_catastro 
       and lic.rol = lin.rol 
       and lic.tipo = lin.tipo 
       and lic.num_linea = lin.num_linea
  left join avaluo20.eac_base eab 
        on eab.id_proceso = pro.id
       and eab.eac_base = lin.eac_base
       and eab.eac = pro.eac
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = lin.cod_comuna
  left join avaluo20.direccion_regional dre
        on dre.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.area_homogenea aho -- deberia ser el area homogenea del catastro!
        on aho.id_proceso = pro.id
       and aho.cod_comuna = pre.cod_comuna 
       and aho.cod_ah = lic.cod_ah
  left join destino dep 
        on dep.cod_destino = pre.cod_destino
  left join destino del 
        on del.cod_destino = lin.cod_destino
  left join clase cls -- deberia ser la clase del catastro
        on cls.id_proceso = pro.id
       and cls.cod_clase = lin.cod_clase

 -- where pre.cod_comuna = '01211' -- Alto Hospicio

  into outfile 'export/lineas.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
