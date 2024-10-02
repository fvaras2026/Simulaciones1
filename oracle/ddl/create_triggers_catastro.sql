create or replace trigger avl_catastro.trg_insert_predio before insert on avl_catastro.predio
for each row
begin
    :new.fecha_insert := sysdate;
    :new.fecha_inicio_estado := :new.fecha_inicio_vigencia;
end;
/

create or replace trigger avl_catastro.trg_update_predio before update on avl_catastro.predio
for each row
begin
    insert into avl_catastro.predio_historia(
        rol_cnp,
        fecha_insert,
        eac,
        eac_base,
        cod_comuna_cnp,
        manzana_cnp,
        predio_cnp,
        rol_actual,
        cod_comuna_actual,
        manzana_actual,
        predio_actual,
        rol_cnp_padre,
        tipo,
        tipo_sne,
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
        volumen_construccion,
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
        fin_periodo_sobretasa,
        fecha_inicio_vigencia,
        fecha_fin_vigencia,
        fecha_inicio_estado,
        fecha_fin_estado
    )
    values(
        :old.rol_cnp,
        sysdate,
        :old.eac,
        :old.eac_base,
        :old.cod_comuna_cnp,
        :old.manzana_cnp,
        :old.predio_cnp,
        :old.rol_actual,
        :old.cod_comuna_actual,
        :old.manzana_actual,
        :old.predio_actual,
        :old.rol_cnp_padre,
        :old.tipo,
        :old.tipo_sne,
        :old.tipo_camino,
        :old.distancia_a_camino,
        :old.tiene_bien_comun,
        :old.cod_destino,
        :old.cod_ubicacion,
        :old.id_calculo,
        :old.superficie,
        :old.superficie_terreno,
        :old.superficie_construccion,
        :old.superficie_hijos,
        :old.volumen_construccion,
        :old.otro,
        :old.avaluo_terreno,
        :old.avaluo_construccion,
        :old.avaluo_global,
        :old.avaluo_agroindustrial,
        :old.avaluo_casa_patronal,
        :old.avaluo_obras_complementarias,
        :old.avaluo_total,
        :old.avaluo_exento,
        :old.moneda_avaluo_exento,
        :old.tipo_abandono,
        :old.anulacion_sobretasa,
        :old.inicio_periodo_sobretasa,
        :old.fin_periodo_sobretasa,
        :old.fecha_inicio_vigencia,
        :old.fecha_fin_vigencia,
        :old.fecha_inicio_estado,
        :new.fecha_inicio_estado
    );

    :new.fecha_update := sysdate;
end;
/

create or replace trigger avl_catastro.trg_update_predio_exencion before update on avl_catastro.predio_exencion
for each row
begin
    insert into avl_catastro.predio_exencion_historia(
        rol_cnp,
        cod_exencion,
        ano_exencion,
        fecha_historia
    )
    values(
        :old.rol_cnp,
        :old.cod_exencion,
        :old.ano_exencion,
        sysdate
    );

    :new.fecha_modificacion := sysdate;
end;
/

create or replace trigger avl_catastro.trg_update_linea before update on avl_catastro.linea
for each row
begin
    insert into avl_catastro.linea_historia(
        rol_cnp,
        tipo_linea,
        linea,
        fecha_historia,
        cod_comuna_cnp,
        manzana_cnp,
        predio_cnp,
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
        fondo_calc,
        fondo_ext,
        cuoc_frente_fondo,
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
        coef_superficie
    )
    values(
        :old.rol_cnp,
        :old.tipo_linea,
        :old.linea,
        sysdate,
        :old.cod_comuna_cnp,
        :old.manzana_cnp,
        :old.predio_cnp,
        :old.superficie,
        :old.cantidad_pisos,
        :old.destino,
        :old.ano_construccion,
        :old.clase_construccion,
        :old.calidad_construccion,
        :old.sector,
        :old.clase_suelo,
        :old.area_homogenea,
        :old.frente,
        :old.fondo_calc,
        :old.fondo_ext,
        :old.cuoc_frente_fondo,
        :old.cod_coef_caso_excepcional,
        :old.cod_exencion,
        :old.coef_comuna,
        :old.coef_condicion,
        :old.coef_corrector_comercial,
        :old.coef_depreciacion,
        :old.coef_guia_comercial,
        :old.coef_otros,
        :old.coef_rebaja_camino,
        :old.coef_altura,
        :old.coef_area_homogenea,
        :old.coef_corrector_terreno,
        :old.coef_caso_excepcional,
        :old.coef_frente_fondo,
        :old.coef_guia_terreno,
        :old.coef_superficie
    );

    :new.fecha_modificacion := sysdate;
end;
/

create or replace trigger avl_catastro.trg_update_bien_comun before update on avl_catastro.bien_comun
for each row
begin
    insert into avl_catastro.bien_comun_historia(
        rol_predio,
        rol_bien_comun,
        fecha_historia,
        coef_prorrateo
    )
    values(
        :old.rol_predio,
        :old.rol_bien_comun,
        sysdate,
        :old.coef_prorrateo
    );

    :new.fecha_modificacion := sysdate;
end;
/

create or replace trigger avl_catastro.trg_update_cuota_base before update on avl_catastro.cuota_base
for each row
begin
    insert into avl_catastro.cuota_base_historia(
        rol_cnp,
        fecha_historia,
        cuota_comparacion,
        cuota_base,
        cuota_sin_alza_gradual
    )
    values(
        :old.rol_cnp,
        sysdate,
        :old.cuota_comparacion,
        :old.cuota_base,
        :old.cuota_sin_alza_gradual
    );

    :new.fecha_modificacion := sysdate;
end;
/

create or replace trigger avl_catastro.trg_update_cuota_semestral before update on avl_catastro.cuota_semestral
for each row
begin
    insert into avl_catastro.cuota_semestral_historia(
        rol_cnp,
        numero_cuota,
        fecha_historia,
        concepto_giro,
        monto_neto,
        monto_adicional,
        monto_sobretasa,
        monto_total
    )
    values(
        :old.rol_cnp,
        :old.numero_cuota,
        sysdate,
        :old.concepto_giro,
        :old.monto_neto,
        :old.monto_adicional,
        :old.monto_sobretasa,
        :old.monto_total
    );

    :new.fecha_modificacion := sysdate;
end;
/
