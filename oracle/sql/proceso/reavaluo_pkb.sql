create or replace package body avl_proceso.reavaluo_pkg as

procedure crea_proceso_reavaluo(
    p_ano int,
    p_cod_serie varchar2,
    p_importa_predios int default 0
) is
    l_id_proceso int; 
begin
    insert_proceso(p_ano, p_cod_serie, p_importa_predios, l_id_proceso);
    commit;
    
    insert_predios(l_id_proceso);
    commit;

    insert_lineas(l_id_proceso);
    commit;

    insert_bienes_comunes(l_id_proceso);
    commit;
end crea_proceso_reavaluo;

procedure insert_proceso(
    p_ano int,
    p_cod_serie varchar2,
    p_importa_predios int,
    p_id_proceso out int
) is
    l_id_reavaluo int; 
    l_id_param_predio_proceso int;
begin
    select r.id
      into l_id_reavaluo
      from avl_eac.reavaluo r
     where r.ano = p_ano
       and r.cod_serie = p_cod_serie;

    if p_importa_predios = 1 then
        avl_param.crea_param_pkg.crea_param_predios_proceso(
            p_id_reavaluo => l_id_reavaluo);
    end if;

    select pa.id
      into l_id_param_predio_proceso
      from avl_param.param_compuesto pa
     where pa.id_reavaluo = l_id_reavaluo
       and pa.nombre = 'predio_proceso'
       and pa.activo = 1;

    insert into avl_proceso.proceso(tipo, id_reavaluo, id_param_predio_proceso)
    values('reavaluo', l_id_reavaluo, l_id_param_predio_proceso)
    returning id into p_id_proceso;
end insert_proceso;

procedure insert_predios(
    p_id_proceso int
) is
begin
    -- insert predios indicados en predio_proceso
    insert into avl_proceso.predio(
           id_proceso,
           rol_cnp,
           eac,
           eac_base,
           cod_comuna_actual,
           manzana_actual,
           predio_actual,
           rol_cnp_padre,
           tipo,
           tipo_sne,
           es_sne,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           id_calculo,
           superficie,
           superficie_terreno,
           superficie_construccion,
           superficie_hijos,
           superficie_agregada,
           volumen_construccion,
           fecha_inicio_vigencia,
           fecha_fin_vigencia,
           piso_maximo,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_total,
           avaluo_exento,
           moneda_avaluo_exento,
           tipo_abandono,
           anulacion_sobretasa,
           inicio_periodo_sobretasa,
           fin_periodo_sobretasa
    )
    select pr.id,
           p.rol_cnp,
           e.eac,
           e.eac_base,
           p.cod_comuna_actual,
           p.manzana_actual,
           p.predio_actual,
           p.rol_cnp_padre,
           p.tipo,
           p.tipo_sne,
           p.es_sne,
           p.tipo_camino,
           p.distancia_a_camino,
           p.tiene_bien_comun,
           p.cod_destino,
           p.cod_ubicacion,
           p.id_calculo,
           p.superficie,
           p.superficie_terreno,
           p.superficie_construccion,
           p.superficie_hijos,
           p.superficie_agregada,
           p.volumen_construccion,
           p.fecha_inicio_vigencia,
           p.fecha_fin_vigencia,
           p.piso_maximo,
           p.otro,
           a.avaluo_terreno,
           a.avaluo_construccion,
           a.avaluo_global,
           a.avaluo_agroindustrial,
           a.avaluo_casa_patronal,
           a.avaluo_obras_complementarias,
           a.avaluo_total,
           a.avaluo_exento,
           a.moneda_avaluo_exento,
           p.tipo_abandono,
           p.anulacion_sobretasa,
           p.inicio_periodo_sobretasa,
           p.fin_periodo_sobretasa
      from avl_proceso.proceso pr
      join avl_param.predio pp 
            on pp.id_param = pr.id_param_predio_proceso
      join avl_catastro.predio p
            on p.rol_cnp = pp.rol_cnp
      join avl_catastro.predio_eac e 
            on e.rol_cnp = pp.rol_cnp
      left join avl_catastro.avaluo_predio a
            on a.rol_cnp = pp.rol_cnp
           and sysdate between a.fecha_inicio_vigencia and coalesce(a.fecha_fin_vigencia, date '3000-01-01')
     where pr.id = p_id_proceso;

    -- insert predios hijos
    insert into avl_proceso.predio(
           id_proceso,
           rol_cnp,
           eac,
           eac_base,
           cod_comuna_actual,
           manzana_actual,
           predio_actual,
           rol_cnp_padre,
           tipo,
           tipo_sne,
           es_sne,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           id_calculo,
           superficie,
           superficie_terreno,
           superficie_construccion,
           superficie_hijos,
           superficie_agregada,
           volumen_construccion,
           fecha_inicio_vigencia,
           fecha_fin_vigencia,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_total,
           avaluo_exento,
           moneda_avaluo_exento,
           tipo_abandono,
           anulacion_sobretasa,
           inicio_periodo_sobretasa,
           fin_periodo_sobretasa
    )
    select padre.id_proceso,
           p.rol_cnp,
           e.eac,
           e.eac_base,
           p.cod_comuna_actual,
           p.manzana_actual,
           p.predio_actual,
           p.rol_cnp_padre,
           p.tipo,
           p.tipo_sne,
           p.es_sne,
           p.tipo_camino,
           p.distancia_a_camino,
           p.tiene_bien_comun,
           p.cod_destino,
           p.cod_ubicacion,
           p.id_calculo,
           p.superficie,
           p.superficie_terreno,
           p.superficie_construccion,
           p.superficie_hijos,
           p.superficie_agregada,
           p.volumen_construccion,
           p.fecha_inicio_vigencia,
           p.fecha_fin_vigencia,
           p.otro,
           a.avaluo_terreno,
           a.avaluo_construccion,
           a.avaluo_global,
           a.avaluo_agroindustrial,
           a.avaluo_casa_patronal,
           a.avaluo_obras_complementarias,
           a.avaluo_total,
           a.avaluo_exento,
           a.moneda_avaluo_exento,
           p.tipo_abandono,
           p.anulacion_sobretasa,
           p.inicio_periodo_sobretasa,
           p.fin_periodo_sobretasa
      from avl_proceso.predio padre
      join avl_catastro.predio p -- hijo
            on p.rol_cnp_padre = padre.rol_cnp
           and p.es_predio_hijo = 1
      join avl_catastro.predio_eac e 
            on e.rol_cnp = p.rol_cnp
      left join avl_catastro.avaluo_predio a
            on a.rol_cnp = p.rol_cnp
           and sysdate between a.fecha_inicio_vigencia and coalesce(a.fecha_fin_vigencia, date '3000-01-01')
      left join avl_proceso.predio h -- hijo ya insertado (para omitir)
            on h.id_proceso = padre.id_proceso
           and h.rol_cnp = p.rol_cnp
     where padre.id_proceso = p_id_proceso
       and padre.es_predio_padre = 1
       and h.rol_cnp is null;

    -- insert bienes comunes
    insert into avl_proceso.predio(
           id_proceso,
           rol_cnp,
           eac,
           eac_base,
           cod_comuna_actual,
           manzana_actual,
           predio_actual,
           rol_cnp_padre,
           tipo,
           tipo_sne,
           es_sne,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           id_calculo,
           superficie,
           superficie_terreno,
           superficie_construccion,
           superficie_hijos,
           superficie_agregada,
           volumen_construccion,
           fecha_inicio_vigencia,
           fecha_fin_vigencia,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_total,
           avaluo_exento,
           moneda_avaluo_exento,
           tipo_abandono,
           anulacion_sobretasa,
           inicio_periodo_sobretasa,
           fin_periodo_sobretasa
    )
    select distinct
           pr.id_proceso,
           p.rol_cnp,
           e.eac,
           e.eac_base,
           p.cod_comuna_actual,
           p.manzana_actual,
           p.predio_actual,
           p.rol_cnp_padre,
           p.tipo,
           p.tipo_sne,
           p.es_sne,
           p.tipo_camino,
           p.distancia_a_camino,
           p.tiene_bien_comun,
           p.cod_destino,
           p.cod_ubicacion,
           p.id_calculo,
           p.superficie,
           p.superficie_terreno,
           p.superficie_construccion,
           p.superficie_hijos,
           p.superficie_agregada,
           p.volumen_construccion,
           p.fecha_inicio_vigencia,
           p.fecha_fin_vigencia,
           p.otro,
           a.avaluo_terreno,
           a.avaluo_construccion,
           a.avaluo_global,
           a.avaluo_agroindustrial,
           a.avaluo_casa_patronal,
           a.avaluo_obras_complementarias,
           a.avaluo_total,
           a.avaluo_exento,
           a.moneda_avaluo_exento,
           p.tipo_abandono,
           p.anulacion_sobretasa,
           p.inicio_periodo_sobretasa,
           p.fin_periodo_sobretasa
      from avl_proceso.predio pr
      join avl_catastro.bien_comun b
            on b.rol_cnp_predio = pr.rol_cnp
      join avl_catastro.predio p -- bien comun
            on p.rol_cnp = b.rol_cnp_bien_comun
           and p.es_bien_comun = 1
      join avl_catastro.predio_eac e 
            on e.rol_cnp = p.rol_cnp
      left join avl_catastro.avaluo_predio a
            on a.rol_cnp = p.rol_cnp
           and sysdate between a.fecha_inicio_vigencia and coalesce(a.fecha_fin_vigencia, date '3000-01-01')
      left join avl_proceso.predio b0 -- bien comun ya insertado (para omitir)
            on b0.id_proceso = pr.id_proceso
           and b0.rol_cnp = p.rol_cnp
     where pr.id_proceso = p_id_proceso
       and pr.tiene_bien_comun = 1
       and b0.rol_cnp is null;

    insert into avl_proceso.exencion_predio(
           id_proceso,
           rol_cnp,
           cod_exencion,
           ano_exencion,
           factor_exencion)
    select p_id_proceso,
           pe.rol_cnp,
           pe.cod_exencion,
           pe.ano_exencion,
           e.factor
      from avl_proceso.predio p
      join avl_catastro.exencion_predio pe
            on pe.rol_cnp = p.rol_cnp
      join avl_general.exencion_predios e
            on e.codigo = pe.cod_exencion
     where p.id_proceso = p_id_proceso;
end insert_predios;

procedure insert_lineas(
    p_id_proceso int
) is
begin
    insert into avl_proceso.linea (
           id_proceso,
           rol_cnp,
           tipo_linea,
           linea,
           superficie,
           cantidad_pisos,
           cod_destino,
           ano_construccion,
           clase_construccion,
           calidad_construccion,
           cod_condicion_especial,
           sector,
           clase_suelo,
           area_homogenea,
           frente,
           fondo_ext,
           cod_coef_caso_excepcional,
           cod_exencion,
           coef_comuna,
           coef_condicion,
           coef_corrector_comercial,
           coef_depreciacion,
           coef_guia_comercial,
           coef_otros,
           coef_rebaja_camino,
           coef_altura,
           coef_area_homogenea,
           coef_corrector_terreno,
           coef_caso_excepcional,
           coef_frente_fondo,
           coef_guia_terreno,
           coef_superficie,
           avaluo)
    select p_id_proceso,
           l.rol_cnp,
           l.tipo_linea,
           l.linea,
           l.superficie,
           l.cantidad_pisos,
           l.cod_destino,
           l.ano_construccion,
           l.clase_construccion,
           l.calidad_construccion,
           l.cod_condicion_especial,
           l.sector,
           l.clase_suelo,
           l.area_homogenea,
           l.frente,
           l.fondo_ext,
           l.cod_coef_caso_excepcional,
           l.cod_exencion,
           l.coef_comuna,
           l.coef_condicion,
           l.coef_corrector_comercial,
           l.coef_depreciacion,
           l.coef_guia_comercial,
           l.coef_otros,
           l.coef_rebaja_camino,
           l.coef_altura,
           l.coef_area_homogenea,
           l.coef_corrector_terreno,
           l.coef_caso_excepcional,
           l.coef_frente_fondo,
           l.coef_guia_terreno,
           l.coef_superficie,
           a.avaluo
      from avl_proceso.predio p
      join avl_catastro.linea l
            on l.rol_cnp = p.rol_cnp
      left join avl_catastro.avaluo_predio ap
            on ap.rol_cnp = p.rol_cnp
           and sysdate between ap.fecha_inicio_vigencia and coalesce(ap.fecha_fin_vigencia, date '3000-01-01')
      left join avl_catastro.avaluo_linea a
            on a.rol_cnp = p.rol_cnp
           and a.tipo_linea = l.tipo_linea
           and a.linea = l.linea
           and a.fecha_inicio_vigencia = ap.fecha_inicio_vigencia
     where p.id_proceso = p_id_proceso;
end insert_lineas;

procedure insert_bienes_comunes(
    p_id_proceso int
) is
begin
    insert into avl_proceso.bien_comun (
           id_proceso,
           rol_cnp_predio,
           rol_cnp_bien_comun,
           coef_prorrateo)
    select p_id_proceso,
           b.rol_cnp_predio,
           b.rol_cnp_bien_comun,
           b.coef_prorrateo
      from avl_proceso.predio p
      join avl_catastro.bien_comun b
            on b.rol_cnp_predio = p.rol_cnp
     where p.id_proceso = p_id_proceso;
end insert_bienes_comunes;

end reavaluo_pkg;
/
