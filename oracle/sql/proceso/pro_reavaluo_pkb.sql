create or replace package body avl_proceso.pro_reavaluo as

procedure crea_proceso_reavaluo(
    p_ano integer,
    p_cod_serie varchar2
) is
begin
    insert_proceso(p_ano, p_cod_serie);
    insert_predios(p_ano, p_cod_serie);
end crea_proceso_reavaluo;

procedure insert_proceso(
    p_ano integer,
    p_cod_serie varchar2
) is
begin
    insert into avl_proceso.proceso(tipo, id_reavaluo)
    select 'simulacion', r.id
      from avl_eac.reavaluo r
     where r.ano = p_ano
       and r.cod_serie = p_cod_serie;
end insert_proceso;

procedure insert_predios(
    p_ano integer,
    p_cod_serie varchar2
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
    select s.id,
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
      from avl_catastro.predio p
      join avl_eac.reavaluo r
            on r.ano = p_ano
           and r.cod_serie = p_cod_serie
      join avl_proceso.proceso s
            on s.id_reavaluo = r.id;

    insert into avl_proceso.predio_exencion(
           id_proceso,
           rol_cnp,
           cod_exencion,
           ano_exencion,
           factor_exencion)
    select s.id,
           pe.rol_cnp,
           pe.cod_exencion,
           pe.ano_exencion,
           e.factor
      from avl_catastro.predio_exencion pe
      join avl_general.exencion_predios e
            on e.codigo = pe.cod_exencion
      join avl_eac.reavaluo r
            on r.ano = p_ano
           and r.cod_serie = p_cod_serie
      join avl_proceso.proceso s
            on s.id_reavaluo = r.id;
end insert_predios;

end pro_reavaluo;
/
