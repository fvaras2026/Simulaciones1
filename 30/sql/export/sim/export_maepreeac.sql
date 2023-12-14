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
       'grupo_comunas',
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
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       coalesce(p.eac_base, ' ') eac,
       coalesce(p.cod_destino, ' ') destino,
       coalesce(p.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(p.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(p.cod_ubicacion, ' ') ubicacion,
       coalesce(p.avaluo, 0) avaluo_total,
       coalesce(p.avaluo_exento_dw, 0) avaluo_exento,
       -- TODO: registra tipo avaluo exento catastro, si es que tiene sentido
       case when p.moneda_avaluo_exento_dw is null then '' else 'M' end as tipo_avaluo_exento,
       coalesce(p.avaluo_terreno, 0) avaluo_terreno,
       coalesce(p.avaluo_construccion, 0) avaluo_construccion,
       coalesce(lpad(pe1.cod_exencion, 3, '0'), ' ') exencion1,
       coalesce(lpad(pe2.cod_exencion, 3, '0'), ' ') exencion2,
       coalesce(pe1.ano_exencion, ' ') fin_exencion1,
       coalesce(pe2.ano_exencion, ' ') fin_exencion2,
       coalesce(cgc.cod_grupo_comunas, '0') grupo_comunas,
       coalesce(p.otro, ' ') otro,
       case when p.tipo = 'BC' then 'S' else 'N' end es_bien_comun,
       case when p.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when p.tipo = 'RP' then 'S' else 'N' end es_padre,
       coalesce(p.eac_base, ' ') eac_base,
       coalesce(substr(p.rol_padre, 1, 5), '0') comuna_padre,
       coalesce(substr(p.rol_padre, 6, 5), '0') manzana_padre,
       coalesce(substr(p.rol_padre, 11, 5), '0') predio_padre,
       coalesce(pe.num_partes, 0) num_partes,
       -- TODO: registrar unidades bc1 y bc2, si tiene comun
       0 as unidades_bc1,
       0 as unidades_bc2,
       coalesce(p.anulacion_sobretasa, ' ') anulacion_sobretasa,
       coalesce(p.avaluo_global, 0) avaluo_global,
       coalesce(p.avaluo_global, 0) avaluo_global_vig, -- ?
       coalesce(pe.cod_ah, ' ') ah,
       coalesce(p.tipo_abandono, ' ') tipo_abandono,
       coalesce(p.inicio_sobretasa, 0) inicio_sobretasa,
       coalesce(p.fin_periodo, 0) fin_sobretasa,
       round(coalesce(pe1.factor_exencion * 100, 0), 2) factor_exencion1,
       round(coalesce(pe2.factor_exencion * 100, 0), 2) factor_exencion2,
       coalesce(p.piso_maximo, 0) piso,
       '---' marca_municipal
  from avaluo30.v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  left join av30_catastro_ext.predio pe
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro.predio_exencion pe1
        on pe1.id_proceso = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_proceso = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  left join av30_param_construccion.comuna_grupo_comunas cgc
        on cgc.id_proceso = s.id
       and cgc.cod_comuna = p.cod_comuna
 order by
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp
       ) t
 -- where sco.id = 334
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/maepreeac.csv' 
  -- into outfile 'export/sim/maepreeac.csv' 
fields terminated by '|' 
 lines terminated by '\n';
