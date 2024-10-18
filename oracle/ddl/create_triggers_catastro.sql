create or replace trigger avl_catastro.trg_insert_predio before insert on avl_catastro.predio
for each row
begin
    :new.fecha_insert := sysdate;
    :new.fecha_inicio_estado := :new.fecha_inicio_vigencia;
end;
/

-- TODO: indicar que este trigger solo aplica a cambios en datos de negocio
create or replace trigger avl_catastro.trg_update_predio before update on avl_catastro.predio
for each row
declare
    l_rol_cnp varchar2(15);
    l_fecha_modificacion date;
    l_row avl_catastro.predio_historia%rowtype;
    l_row_vigente avl_catastro.predio_historia%rowtype;
    l_cambios_historia avl_catastro.predio_historia%rowtype;
    l_count_modificaciones_posteriores integer;
    l_cambios integer;
begin
    l_rol_cnp := :old.rol_cnp;
    l_fecha_modificacion := :new.fecha_inicio_estado;

    -- se obtienen modificaciones posteriores
    -- a la que se ha ingresado
    select count(*)
      into l_count_modificaciones_posteriores
      from avl_catastro.predio_historia
     where rol_cnp = l_rol_cnp
       and fecha_inicio_estado > l_fecha_modificacion;
    
    if l_count_modificaciones_posteriores = 0 then
        -- no hay modificaciones posteriores,
        -- se registran valores actuales
        l_row.rol_cnp := l_rol_cnp;
        l_row.eac := :old.eac;
        l_row.eac_base := :old.eac_base;
        l_row.cod_comuna_cnp := :old.cod_comuna_cnp;
        l_row.manzana_cnp := :old.manzana_cnp;
        l_row.predio_cnp := :old.predio_cnp;
        l_row.rol_actual := :old.rol_actual;
        l_row.cod_comuna_actual := :old.cod_comuna_actual;
        l_row.manzana_actual := :old.manzana_actual;
        l_row.predio_actual := :old.predio_actual;
        l_row.rol_cnp_padre := :old.rol_cnp_padre;
        l_row.tipo := :old.tipo;
        l_row.tipo_sne := :old.tipo_sne;
        l_row.tipo_camino := :old.tipo_camino;
        l_row.distancia_a_camino := :old.distancia_a_camino;
        l_row.tiene_bien_comun := :old.tiene_bien_comun;
        l_row.cod_destino := :old.cod_destino;
        l_row.cod_ubicacion := :old.cod_ubicacion;
        l_row.id_calculo := :old.id_calculo;
        l_row.superficie := :old.superficie;
        l_row.superficie_terreno := :old.superficie_terreno;
        l_row.superficie_construccion := :old.superficie_construccion;
        l_row.superficie_hijos := :old.superficie_hijos;
        l_row.volumen_construccion := :old.volumen_construccion;
        l_row.otro := :old.otro;
        l_row.avaluo_terreno := :old.avaluo_terreno;
        l_row.avaluo_construccion := :old.avaluo_construccion;
        l_row.avaluo_global := :old.avaluo_global;
        l_row.avaluo_agroindustrial := :old.avaluo_agroindustrial;
        l_row.avaluo_casa_patronal := :old.avaluo_casa_patronal;
        l_row.avaluo_obras_complementarias := :old.avaluo_obras_complementarias;
        l_row.avaluo_total := :old.avaluo_total;
        l_row.avaluo_exento := :old.avaluo_exento;
        l_row.moneda_avaluo_exento := :old.moneda_avaluo_exento;
        l_row.tipo_abandono := :old.tipo_abandono;
        l_row.anulacion_sobretasa := :old.anulacion_sobretasa;
        l_row.inicio_periodo_sobretasa := :old.inicio_periodo_sobretasa;
        l_row.fin_periodo_sobretasa := :old.fin_periodo_sobretasa;
        l_row.fecha_inicio_vigencia := :old.fecha_inicio_vigencia;
        l_row.fecha_fin_vigencia := :old.fecha_fin_vigencia;
        l_row.fecha_inicio_estado := :old.fecha_inicio_estado;
    
        -- estado anterior termina en la fecha de la modificacion
        l_row.fecha_fin_estado := l_fecha_modificacion;
    else
        -- se obtienen valores vigentes al momento de la modificacion
        -- (primera modificacion con fecha_fin_estado > fecha de esta modificacion)
        select *
          into l_row_vigente
          from avl_catastro.predio_historia h
         where h.rol_cnp = l_rol_cnp
           and l_fecha_modificacion between h.fecha_inicio_estado and h.fecha_fin_estado - 1/24/60/60;

        -- actualizacion fecha fin estado de historia que se achica
        update avl_catastro.predio_historia h
           set h.fecha_fin_estado = l_fecha_modificacion,
               h.fecha_update = sysdate
         where h.rol_cnp = l_rol_cnp
           and l_fecha_modificacion between h.fecha_inicio_estado and h.fecha_fin_estado - 1/24/60/60;

        -- sobre los valores vigentes, se modifican los datos que cambiaron
        l_row := l_row_vigente;
        if coalesce(:old.eac, 0) <> coalesce(:new.eac, 0) then 
            l_row.eac := :new.eac; 
        end if;
        if coalesce(:old.cod_ubicacion, '_') <> coalesce(:new.cod_ubicacion, '_') then 
            l_row.cod_ubicacion := :new.cod_ubicacion; 
        end if;
        if coalesce(:old.cod_destino, '_') <> coalesce(:new.cod_destino, '_') then 
            l_row.cod_destino := :new.cod_destino; 
        end if;
        if coalesce(:old.superficie, -1) <> coalesce(:new.superficie, -1) then 
            l_row.superficie := :new.superficie; 
        end if;
        if coalesce(:old.otro, '_') <> coalesce(:new.otro, '_') then 
            l_row.otro := :new.otro; 
        end if;
        -- ...
    
        -- periodo que se agrega se inicia en la fecha de la modificacion
        l_row.fecha_inicio_estado := l_fecha_modificacion;

        -- periodo que se agrega no modifica periodo vigente
        :new.fecha_inicio_estado := :old.fecha_inicio_estado;
    end if;

    l_row.fecha_insert := sysdate;

    insert into avl_catastro.predio_historia values l_row;

    if l_count_modificaciones_posteriores > 0 then
        -- hay modificaciones posteriores a la que se ha ingresado,
        -- a continuacion se provee consistencia
        for historia in (select * 
                           from avl_catastro.predio_historia h
                          where h.rol_cnp = l_rol_cnp
                            and l_fecha_modificacion < h.fecha_inicio_estado
                          order by h.fecha_inicio_estado,
                                h.fecha_fin_estado,
                                h.fecha_insert)
        loop
            l_cambios := 0;

            if -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.eac, 0) = coalesce(l_row_vigente.eac, 0) and
               -- el usuario registro un cambio en esta columna
               coalesce(:old.eac, 0) <> coalesce(:new.eac, 0) and
               -- esta columna se mantiene en el ciclo de cambios
               l_cambios_historia.eac is null
            then 
                historia.eac := :new.eac; 
                l_cambios := 1;
            else
                l_cambios_historia.eac := 0;
            end if;
            
            if -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.cod_ubicacion, '_') = coalesce(l_row_vigente.cod_ubicacion, '_') and
               -- el usuario registro un cambio en esta columna
               coalesce(:old.cod_ubicacion, '_') <> coalesce(:new.cod_ubicacion, '_') and
               -- esta columna se mantiene en el ciclo de cambios
               l_cambios_historia.cod_ubicacion is null
            then 
                historia.cod_ubicacion := :new.cod_ubicacion; 
                l_cambios := 1;
            else
                l_cambios_historia.cod_ubicacion := '_';
            end if;
            
            if -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.cod_destino, '_') = coalesce(l_row_vigente.cod_destino, '_') and
               -- el usuario registro un cambio en esta columna
               coalesce(:old.cod_destino, '_') <> coalesce(:new.cod_destino, '_') and
               -- esta columna se mantiene en el ciclo de cambios
               l_cambios_historia.cod_destino is null
            then 
                historia.cod_destino := :new.cod_destino; 
                l_cambios := 1;
            else
                l_cambios_historia.cod_destino := '_';
            end if;
            
            if -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.superficie, -1) = coalesce(l_row_vigente.superficie, -1) and
               -- el usuario registro un cambio en esta columna
               coalesce(:old.superficie, -1) <> coalesce(:new.superficie, -1) and
               -- esta columna se mantiene en el ciclo de cambios
               l_cambios_historia.superficie is null
            then 
                historia.superficie := :new.superficie; 
                l_cambios := 1;
            else
                l_cambios_historia.superficie := -1;
            end if;
            
            if -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.otro, '_') = coalesce(l_row_vigente.otro, '_') and
               -- el usuario registro un cambio en esta columna
               coalesce(:old.otro, '_') <> coalesce(:new.otro, '_') and
               -- esta columna se mantiene en el ciclo de cambios
               l_cambios_historia.otro is null
            then 
                historia.otro := :new.otro; 
                l_cambios := 1;
            else
                l_cambios_historia.otro := '_';
            end if;
            -- ...

            exit when l_cambios = 0;

            update avl_catastro.predio_historia h
               set h.eac = historia.eac,
                   h.cod_ubicacion = historia.cod_ubicacion,
                   h.cod_destino = historia.cod_destino,
                   h.superficie = historia.superficie,
                   h.otro = historia.otro,
                   h.fecha_update = sysdate
             where h.rol_cnp = l_rol_cnp
               and h.fecha_insert = historia.fecha_insert;
        end loop;

        -- se ve que cambios permanecen
        if l_cambios_historia.eac is not null then 
            :new.eac := :old.eac; 
        end if;
        if l_cambios_historia.cod_ubicacion is not null then 
            :new.cod_ubicacion := :old.cod_ubicacion; 
        end if;
        if l_cambios_historia.cod_destino is not null then 
            :new.cod_destino := :old.cod_destino; 
        end if;
        if l_cambios_historia.superficie is not null then 
            :new.superficie := :old.superficie; 
        end if;
        if l_cambios_historia.otro is not null then 
            :new.otro := :old.otro; 
        end if;
        -- ...
    end if;

    :new.fecha_update := sysdate;
end;
/

/*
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
        rol_cnp_predio,
        rol_cnp_bien_comun,
        fecha_historia,
        coef_prorrateo
    )
    values(
        :old.rol_cnp_predio,
        :old.rol_cnp_bien_comun,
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
*/
