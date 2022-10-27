select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac',
       'cod_destino',
       'inicio_vigencia',
       'fin_vigencia',
       'ubicacion',
       'avaluo_total',
       'avaluo_exento',
       'tipo_exencion',
       'avaluo_terreno',
       'avaluo_construccion',
       'exencion_1',
       'exencion_2',
       'fin_exencion_1',
       'fin_exencion_2',
       'grupo_comunal',
       'ind_otro', -- otro1, otro2, otro3, otro4, tamano 8, al parecer campos se separan con espacios
       'es_bien_comun',
       'tiene_bien_comun',
       'es_padre',
       'eac_padre',
       'comuna_cnp_padre',
       'manzana_cnp_padre',
       'predio_cnp_padre',
       'num_hijos',
       'unidades_bien_comun_1',
       'unidades_bien_comun_2',
       'tipo_anulacion_sobretasa',
       'avaluo_global',
       'avaluo_global_anterior',
       'area_homogenea',
       'ind_abandono',
       'periodo_inicio_sobretasa',
       'periodo_fin_sobretasa',
       'porcentaje_exencion_1',
       'porcentaje_exencion_2',
       'piso_maximo',
       'marca_declaracion_municipal'
       -- 'superficie'

 union all

select *
  from (
select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       lpad(pre.eac_base, 2, '0') eac,
       coalesce(pre.cod_destino, ' ') destino,
       coalesce(pre.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(pre.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(pre.cod_ubicacion, ' ') ubicacion,
       coalesce(pre.avaluo_total, 0) avaluo_total,
       coalesce(pre.avaluo_exento, 0) avaluo_exento,
       case pre.tipo_avaluo_exento when ''      then 0
                               when 'FCTR1' then 1
                               when 'FCTR2' then 2
                               else              3
       end tipo_exencion,
       coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno, 0) avaluo_terreno,
       coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion, 0) avaluo_construccion,
       coalesce(pre.cod_exencion1, '0') cod_exencion1,
       coalesce(pre.cod_exencion2, '0') cod_exencion2,
       coalesce(pre.ano_exencion1, 0) ano_exencion1,
       coalesce(pre.ano_exencion2, 0) ano_exencion2,
       coalesce(cgc.cod_grupo_comunal, '0') grupo_comunal,
       coalesce(pre.otro, ' ') otro,
       case when pre.tipo = 'BC' then 'S' else 'N' end es_bien_comun,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when pre.tipo = 'RP' then 'S' else 'N' end es_padre,
       coalesce(pre.eac_base, ' ') eac_base,
       coalesce(substr(pre.rol_padre, 1, 5), '0') comuna_padre,
       coalesce(substr(pre.rol_padre, 6, 5), '0') manzana_padre,
       coalesce(substr(pre.rol_padre, 11, 5), '0') predio_padre,
       coalesce(pre.num_partes, 0) num_partes,
       coalesce(pre.unidades_bc_1, 0) unidades_bc1,
       coalesce(pre.unidades_bc_2, 0) unidades_bc2,
       coalesce(pre.anulacion_sobretasa, ' ') anulacion_sobretasa,
       coalesce(pre.avaluo_global, 0) avaluo_global,
       coalesce(prc.avaluo_global, 0) avaluo_global_anterior,
       coalesce(pre.cod_ah, ' ') ah,
       coalesce(pre.tipo_abandono, ' ') tipo_abandono,
       coalesce(pre.inicio_sobretasa, 0) inicio_sobretasa,
       coalesce(pre.fin_periodo, 0) fin_sobretasa,
       coalesce(pre.factor_exencion1 * 100, 0) factor_exencion1,
       coalesce(pre.factor_exencion2 * 100, 0) factor_exencion2,
       coalesce(pre.piso_maximo, 0) piso,
       '---' marca_municipal

  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso s -- proceso avaluo
        on s.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = s.eac
  join avaluo20.predio pre -- predio
        on pre.id_proceso = s.id
  join avaluo20.predio prc -- catastro
        on prc.id_proceso = s.id_catastro
       and prc.rol = pre.rol
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.comuna_grupo_comunal cgc
        on cgc.id_proceso = pre.id_proceso
       and cgc.cod_comuna = pre.cod_comuna
  left join avaluo20.destino des 
        on des.cod_destino = pre.cod_destino
  left join avaluo20.eac eab
        on eab.eac = pre.eac_base
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
 order by 1, 2, 3
       ) t

 -- where sco.id = 334
 limit 20

  into outfile 'export/simpreeac.csv' 
fields terminated by '|' 
 lines terminated by '\n';
