use avaluo20;

delimiter ;
drop procedure if exists cat_copia_sne;
drop procedure if exists cat_copia_sne_contribuciones;
drop procedure if exists cat_copia_sne_lineas;
drop procedure if exists cat_copia_sne_predios;

-- TODO: agregar parametro moneda operacion, para datos contribuciones,
--       y multiplicar por factor que corresponda:
--           avaluo_total_mbase
--           avaluo_exento_mbase
--           avaluo_afecto_mbase = (avaluo_total_mbase - avaluo_exento_mbase) * factor
--           cuota_sobretasa_ext
--           cuota_adicional_ext
--           cuota_neta_bam_mbase
--           cuota_neta1_ext
--           cuota_neta2_ext
--           cuota1_ext
--           cuota2_ext

delimiter //
create 
-- definer = jnavarro 
procedure cat_copia_sne(
    p_id_catastro_base int, -- id proceso base
    p_id_parametros int,    -- id parametros proceso
    p_moneda mediumint,    
    inout p_id_proceso int  -- id catastro generado
)
modifies sql data
begin
    declare l_simulacion int;

    select coalesce(max(s.simulacion), 0) + 1
      into l_simulacion
      from proceso s
      join eac_operacion e
            on e.eac = s.eac;

    -- insert proceo
    call insert_proceso(
            l_simulacion,
            p_id_catastro_base,
            p_id_catastro_base,
            'C',        -- origen: catastro
            'catastro', -- tipo
            'P',        -- tipo simulacion: poblamiento
            p_moneda,
            concat('catastro SNE simulacion ', convert(l_simulacion, char)),
            p_id_proceso);
    commit;
    
    call cat_copia_sne_predios(
             p_id_catastro_base,
             p_id_parametros,
             p_id_proceso);
    commit;

    call cat_copia_sne_lineas(
             p_id_catastro_base,
             p_id_proceso);
    commit;

    call cat_copia_sne_contribuciones(
             p_id_catastro_base,
             p_id_proceso);
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_copia_sne_predios(
    p_id_catastro_base int, -- id proceso base
    p_id_parametros int,    -- id parametros proceso
    p_id_proceso int        -- id catastro generado
)
modifies sql data
begin
    insert into predio(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           num_lineas_terreno,
           num_lineas_construccion,
           rol_padre,
           direccion,
           propietario,
           rut_propietario,
           tipo_camino,
           distancia_camino,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           superficie_construccion,
           volumen_construccion,
           superficie_partes,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           factor_exencion2,
           cod_exencion_ext,
           factor_exencion_ext,
           otro,
           exencion_habitacional,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           cod_ah_anterior,
           cod_ah,
           factor_altura,
           cod_excepcion,
           factor_excepcion,
           factor_frente_fondo,
           factor_superficie,
           factor_comuna_ah,
           factor_guia_terreno,
           factor_corrector_terreno,
           factor_terreno_utilizado,
           valor_unitario_terreno,
           rol_bc_1,
           factor_prorrateo_bc_1,
           avaluo_bc_1,
           avaluo_bc_prorrateado_1,
           unidades_bc_1,
           rol_bc_2,
           factor_prorrateo_bc_2,
           avaluo_bc_2,
           avaluo_bc_prorrateado_2,
           unidades_bc_2,
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior_hist,
           avaluo_total_anterior_ext,
           avaluo_total_anterior_ajustado,
           avaluo_exento_anterior_hist,
           avaluo_exento_comuna_anterior,
           avaluo_exento_partes_anterior,
           avaluo_exento_anterior_ext,
           avaluo_exento_anterior_ajustado,
           factor_actualizacion,
           avaluo_terreno,
           avaluo_terreno_partes,
           avaluo_construccion,
           avaluo_construccion_partes,
           avaluo_global,
           factor_avaluo_global,
           avaluo_partes,
           avaluo_bienes_comunes,
           avaluo_total_ext,
           avaluo_exento_comuna,
           avaluo_exento_partes,
           avaluo_exento_total,
           avaluo_exento_ext,
           tipo_sne,
           hay_reavaluo,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo,
           hay_sobretasa,
           cuota_comparacion,
           cuota_base,
           cuota_sin_benef_alza_gradual)
    select p_id_proceso,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.num_lineas_terreno,
           p.num_lineas_construccion,
           p.rol_padre,
           p.direccion,
           p.propietario,
           p.rut_propietario,
           p.tipo_camino,
           p.distancia_camino,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.superficie_terreno,
           p.superficie_construccion,
           p.volumen_construccion,
           p.superficie_partes,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.cod_exencion1,
           p.ano_exencion1,
           p.factor_exencion1,
           p.cod_exencion2,
           p.ano_exencion2,
           p.factor_exencion2,
           p.cod_exencion_ext,
           p.factor_exencion_ext,
           p.otro,
           p.exencion_habitacional,
           p.tasa_menor_anterior,
           p.tasa_mayor_anterior,
           p.tasa_menor,
           p.tasa_mayor,
           p.cod_ah_anterior,
           p.cod_ah,
           p.factor_altura,
           p.cod_excepcion,
           p.factor_excepcion,
           p.factor_frente_fondo,
           p.factor_superficie,
           p.factor_comuna_ah,
           p.factor_guia_terreno,
           p.factor_corrector_terreno,
           p.factor_terreno_utilizado,
           p.valor_unitario_terreno,
           p.rol_bc_1,
           p.factor_prorrateo_bc_1,
           p.avaluo_bc_1,
           p.avaluo_bc_prorrateado_1,
           p.unidades_bc_1,
           p.rol_bc_2,
           p.factor_prorrateo_bc_2,
           p.avaluo_bc_2,
           p.avaluo_bc_prorrateado_2,
           p.unidades_bc_2,
           p.avaluo_terreno_anterior,
           p.avaluo_construccion_anterior,
           p.avaluo_total_anterior_hist,
           p.avaluo_total_anterior_ext,
           p.avaluo_total_anterior_ajustado,
           p.avaluo_exento_anterior_hist,
           p.avaluo_exento_comuna_anterior,
           p.avaluo_exento_partes_anterior,
           p.avaluo_exento_anterior_ext,
           p.avaluo_exento_anterior_ajustado,
           p.factor_actualizacion,
           p.avaluo_terreno,
           p.avaluo_terreno_partes,
           p.avaluo_construccion,
           p.avaluo_construccion_partes,
           p.avaluo_global,
           p.factor_avaluo_global,
           p.avaluo_partes,
           p.avaluo_bienes_comunes,
           p.avaluo_total_ext,
           p.avaluo_exento_comuna,
           p.avaluo_exento_partes,
           p.avaluo_exento_total,
           p.avaluo_exento_ext,
           p.tipo_sne,
           p.hay_reavaluo,
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_periodo,
           p.hay_sobretasa,
           p.cuota_comparacion,
           p.cuota_base,
           p.cuota_sin_benef_alza_gradual
      from predio p
      join brtmpnosne sne
            on sne.id_proceso = p_id_parametros
           and sne.rol = p.rol
     where p.id_proceso = p_id_catastro_base;

    insert into bien_comun(
           id_proceso,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo)
    select p_id_proceso,
           b.rol_predio,
           b.rol_bien_comun,
           b.factor_prorrateo
      from bien_comun b
      join brtmpnosne sne
            on sne.id_proceso = p_id_parametros
           and sne.rol = b.rol_predio
     where b.id_proceso = p_id_catastro_base;
end;
//

create 
-- definer = jnavarro 
procedure cat_copia_sne_lineas(
    p_id_catastro_base int, -- id proceso base
    p_id_proceso int        -- id catastro generado
)
modifies sql data
begin
    insert into linea(
           id_proceso,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           tipo,
           num_linea,
           ano_construccion,
           cod_ah,
           cod_destino_predio,
           cod_destino,
           cod_clase_catastro,
           cod_clase_mapeo,
           calidad_catastro,
           calidad_mapeo,
           calidad_ext,
           superficie,
           numero_piso,
           frente,
           fondo_ext,
           factor_frente_fondo_calc,
           factor_frente_fondo_ext,
           factor_superficie_calc,
           factor_superficie_ext,
           cod_excepcion_catastro,
           cod_excepcion_ext,
           factor_excepcion_catastro,
           factor_excepcion_ext,
           factor_altura_calc,
           factor_altura_ext,
           factor_comuna_ah_calc,
           factor_comuna_ah_ext,
           factor_guia_terreno_calc,
           factor_guia_terreno_ext,
           factor_corrector_terreno_ext,
           factor_depreciacion_calc,
           factor_depreciacion_ext,
           factor_guia_comercial_calc,
           factor_guia_comercial_ext,
           factor_corrector_comercial_calc,
           factor_corrector_comercial_ext,
           factor_comunal_calc,
           factor_comunal_ext,
           factor_otros_calc,
           factor_otros_ext,
           cod_condicion,
           factor_condicion_calc,
           factor_condicion_ext,
           valor_unitario,
           avaluo_ext,
           dec_cod_est_cons_agr,
           des_tipo_lna_trr,
           des_cod_sec_cmn_agr,
           des_cod_tip_exn,
           des_cod_suelo,
           det_ind_geo,
           det_cfc_uso_exclu)
    select p_id_proceso,
           l.eac_base,
           l.rol,
           l.cod_comuna,
           l.manzana,
           l.num_predio,
           l.tipo,
           l.num_linea,
           l.ano_construccion,
           l.cod_ah,
           l.cod_destino_predio,
           l.cod_destino,
           l.cod_clase_catastro,
           l.cod_clase_mapeo,
           l.calidad_catastro,
           l.calidad_mapeo,
           l.calidad_ext,
           l.superficie,
           l.numero_piso,
           l.frente,
           l.fondo_ext,
           l.factor_frente_fondo_calc,
           l.factor_frente_fondo_ext,
           l.factor_superficie_calc,
           l.factor_superficie_ext,
           l.cod_excepcion_catastro,
           l.cod_excepcion_ext,
           l.factor_excepcion_catastro,
           l.factor_excepcion_ext,
           l.factor_altura_calc,
           l.factor_altura_ext,
           l.factor_comuna_ah_calc,
           l.factor_comuna_ah_ext,
           l.factor_guia_terreno_calc,
           l.factor_guia_terreno_ext,
           l.factor_corrector_terreno_ext,
           l.factor_depreciacion_calc,
           l.factor_depreciacion_ext,
           l.factor_guia_comercial_calc,
           l.factor_guia_comercial_ext,
           l.factor_corrector_comercial_calc,
           l.factor_corrector_comercial_ext,
           l.factor_comunal_calc,
           l.factor_comunal_ext,
           l.factor_otros_calc,
           l.factor_otros_ext,
           l.cod_condicion,
           l.factor_condicion_calc,
           l.factor_condicion_ext,
           l.valor_unitario,
           l.avaluo_ext,
           l.dec_cod_est_cons_agr,
           l.des_tipo_lna_trr,
           l.des_cod_sec_cmn_agr,
           l.des_cod_tip_exn,
           l.des_cod_suelo,
           l.det_ind_geo,
           l.det_cfc_uso_exclu
      from predio p
      join linea l
            on l.id_proceso = p_id_catastro_base
           and l.rol = p.rol
     where p.id_proceso = p_id_proceso;
end;
//

create 
-- definer = jnavarro 
procedure cat_copia_sne_contribuciones(
    p_id_catastro_base int, -- id proceso base
    p_id_proceso int        -- id catastro generado
)
modifies sql data
begin
    insert into contribucion(
           id_proceso,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           ano_vigencia_desde,
           cod_destino,
           avaluo_total_anterior_mbase,
           avaluo_exento_anterior_mbase,
           avaluo_afecto_anterior_mbase,
           avaluo_exento_anterior_ajustado,
           cuota_sin_alza_gradual_anterior_mbase,
           cuota_neta_anterior_mbase,
           cuota_sobretasa_anterior_mbase,
           cuota_adicional_anterior_mbase,
           cuota_comparacion_anterior_mbase,
           cuota_base_anterior_mbase,
           cuota_base_anterior_ind,
           cuota_anterior_mbase,
           concepto_giro_anterior,
           actualizacion_anterior_destino,
           actualizacion_destino_contrib,
           avaluo_total_mbase,
           avaluo_exento_mbase,
           avaluo_afecto_mbase,
           piso_avaluo_tasa1_mbase,
           tasa1,
           piso_avaluo_tasa2_mbase,
           tasa2,
           cuota_base_minima_mbase,
           tiene_sobretasa,
           cuota_comparacion_ext,
           cuota_sin_alza_gradual_ext,
           cuota_sobretasa_ext,
           cuota_adicional_ext,
           cuota_neta1_ext,
           cuota_neta2_ext,
           cuota1_concepto_ext,
           cuota2_concepto_ext,
           cuota1_ext,
           cuota2_ext,
           cuota_neta_bam_mbase,
           cuota_adicional_bam_mbase,
           cuota_sobretasa_bam_mbase,
           afecto,
           exento)

    select p_id_proceso,
           c.eac_base,
           c.rol,
           c.cod_comuna,
           c.manzana,
           c.num_predio,
           c.ano_vigencia_desde,
           c.cod_destino,
           c.avaluo_total_anterior_mbase,
           c.avaluo_exento_anterior_mbase,
           c.avaluo_afecto_anterior_mbase,
           c.avaluo_exento_anterior_ajustado,
           c.cuota_sin_alza_gradual_anterior_mbase,
           c.cuota_neta_anterior_mbase,
           c.cuota_sobretasa_anterior_mbase,
           c.cuota_adicional_anterior_mbase,
           c.cuota_comparacion_anterior_mbase,
           c.cuota_base_anterior_mbase,
           c.cuota_base_anterior_ind,
           c.cuota_anterior_mbase,
           c.concepto_giro_anterior,
           c.actualizacion_anterior_destino,
           c.actualizacion_destino_contrib,
           coalesce(cm.factor_actualizacion, 1) * c.avaluo_total_mbase,
           coalesce(cm.factor_actualizacion, 1) * c.avaluo_exento_mbase,
           coalesce(cm.factor_actualizacion, 1) * (c.avaluo_total_mbase - c.avaluo_exento_mbase),
           c.piso_avaluo_tasa1_mbase,
           c.tasa1,
           c.piso_avaluo_tasa2_mbase,
           c.tasa2,
           c.cuota_base_minima_mbase,
           c.tiene_sobretasa,
           c.cuota_comparacion_ext,
           c.cuota_sin_alza_gradual_ext,
           coalesce(cm.factor_actualizacion, 1) * c.cuota_sobretasa_ext,
           coalesce(cm.factor_actualizacion, 1) * c.cuota_adicional_ext,
           coalesce(cm.factor_actualizacion, 1) * c.cuota_neta1_ext,
           coalesce(cm.factor_actualizacion, 1) * c.cuota_neta2_ext,
           c.cuota1_concepto_ext,
           c.cuota2_concepto_ext,
           coalesce(cm.factor_actualizacion, 1) * c.cuota1_ext,
           coalesce(cm.factor_actualizacion, 1) * c.cuota2_ext,
           coalesce(cm.factor_actualizacion, 1) * c.cuota_neta_bam_mbase,
           coalesce(cm.factor_actualizacion, 1) * c.cuota_adicional_bam_mbase,
           coalesce(cm.factor_actualizacion, 1) * c.cuota_sobretasa_bam_mbase,
           c.afecto,
           c.exento
/*
      from predio p
      join contribucion c
            on c.id_proceso = p_id_catastro_base
           and c.rol = p.rol
     where p.id_proceso = p_id_proceso;
*/
      from proceso s
      join proceso b
            on b.id = p_id_catastro_base
      join predio p
            on p.id_proceso = s.id
      join contribucion c
            on c.id_proceso = b.id
           and c.rol = p.rol
      left join cambio_moneda cm
            on cm.moneda1 = b.moneda
           and cm.moneda2 = s.moneda

     where s.id = p_id_proceso;
end;
//

delimiter ;
