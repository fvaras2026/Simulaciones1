create or replace package body avl_proceso.pro_reavaluo as

procedure crea_proceso_reavaluo(
    p_ano integer,
    p_cod_serie varchar2
) is
   l_id_proceso int; 
begin
    insert_proceso(p_ano, p_cod_serie, l_id_proceso);
    insert_predios(l_id_proceso);
    insert_lineas(l_id_proceso);
    insert_bienes_comunes(l_id_proceso);
end crea_proceso_reavaluo;

procedure insert_proceso(
    p_ano integer,
    p_cod_serie varchar2,
    p_id_proceso out integer
) is
   l_id_reavaluo int; 
begin
    select r.id
      into l_id_reavaluo
      from avl_eac.reavaluo r
     where r.ano = p_ano
       and r.cod_serie = p_cod_serie;

    insert into avl_proceso.proceso(tipo, id_reavaluo)
    values('reavaluo', l_id_reavaluo)
    returning id into p_id_proceso;
end insert_proceso;

procedure insert_predios(
    p_id_proceso integer
) is
begin
    -- TODO: agregar join con lista de predios (SNE), diseñarlo!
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
           semestre_vigencia_desde,
           semestre_vigencia_hasta,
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
    select p_id_proceso,
           p.rol_cnp,
           p.eac,
           p.eac_base,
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
           p.semestre_vigencia_desde,
           p.semestre_vigencia_hasta,
           p.otro,
           p.avaluo_terreno,
           p.avaluo_construccion,
           p.avaluo_global,
           p.avaluo_agroindustrial,
           p.avaluo_casa_patronal,
           p.avaluo_obras_complementarias,
           p.avaluo_total,
           p.avaluo_exento,
           p.moneda_avaluo_exento,
           p.tipo_abandono,
           p.anulacion_sobretasa,
           p.inicio_periodo_sobretasa,
           p.fin_periodo_sobretasa
      from avl_catastro.predio p;

    insert into avl_proceso.predio_exencion(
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
      from avl_catastro.predio_exencion pe
      join avl_general.exencion_predios e
            on e.codigo = pe.cod_exencion;
end insert_predios;

procedure insert_lineas(
    p_id_proceso integer
) is
begin
    insert into avl_proceso.linea (
           id_proceso,
           rol_cnp,
           tipo_linea,
           linea,
           fecha_insercion,
           superficie,
           cantidad_pisos,
           destino,
           ano_construccion,
           clase_construccion,
           calidad_construccion,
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
           l.fecha_insercion,
           l.superficie,
           l.cantidad_pisos,
           l.destino,
           l.ano_construccion,
           l.clase_construccion,
           l.calidad_construccion,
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
           l.avaluo
      from avl_catastro.linea l;
end insert_lineas;

procedure insert_bienes_comunes(
    p_id_proceso integer
) is
begin
    insert into avl_proceso.bien_comun (
           id_proceso,
           rol_predio,
           rol_bien_comun,
           coef_prorrateo)
    select p_id_proceso,
           b.rol_predio,
           b.rol_bien_comun,
           b.coef_prorrateo
      from avl_catastro.bien_comun b;
end insert_bienes_comunes;

end pro_reavaluo;
/
