create or replace trigger avl_catastro.trg_insert_predio before insert on avl_catastro.predio
for each row
begin
    :new.fecha_insert := sysdate;
    :new.fecha_inicio_estado := :new.fecha_inicio_vigencia;
end;
/

/*
-- diseno trg_update_predio:
create trigger before update
begin
    select ... into es_update_retroactivo;

    if es_update_retroactivo = 0 then
        insert into historia(old_values, sysdate);
    else
        select ... into l_row_vigente;

        update historia set fecha_fin_estado = l_fecha_modificacion where l_row_vigente;

        insert into historia(new_values, ...);
    end if;
end;
*/

create or replace trigger avl_catastro.trg_update_predio before update on avl_catastro.predio
for each row
declare
    l_row avl_catastro.historia_predio%rowtype;
    l_hay_modificaciones_posteriores integer;
begin
    -- se ve si hay modificaciones posteriores
    -- a la que se ha ingresado
    -- (TODO: repensar esto, en este momento pierde sentido,
    -- la modificacion retroactiva se realiza mediante un SP,
    -- que modifica la tabla predio, pero no la fecha_inicio_estado,
    -- por lo que no hay modificaciones posteriores, se entra al IF,
    -- y funciona bien, parece que hay que eliminar el IF, y pensar
    -- que seguridad habria que agregar: por ejemplo, parece ser
    -- que no se deberia modificar fecha_inicio_estado por una fecha
    -- anterior, eso significaria que no se esta pasando por el SP...)
    select count(*)
      into l_hay_modificaciones_posteriores
      from dual
     where exists (select 1
                     from avl_catastro.historia_predio
                    where rol_cnp = :old.rol_cnp
                      and fecha_inicio_estado > :new.fecha_inicio_estado);
    
    if l_hay_modificaciones_posteriores = 0 then
        -- no hay modificaciones posteriores,
        -- modificacion es sobre estado actual,
        -- se registran valores actuales en historia
        l_row.rol_cnp := :old.rol_cnp;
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
        l_row.tipo_abandono := :old.tipo_abandono;
        l_row.anulacion_sobretasa := :old.anulacion_sobretasa;
        l_row.inicio_periodo_sobretasa := :old.inicio_periodo_sobretasa;
        l_row.fin_periodo_sobretasa := :old.fin_periodo_sobretasa;
        l_row.fecha_inicio_vigencia := :old.fecha_inicio_vigencia;
        l_row.fecha_fin_vigencia := :old.fecha_fin_vigencia;
        l_row.fecha_inicio_estado := :old.fecha_inicio_estado;
    
        -- estado anterior termina en la fecha de la modificacion
        l_row.fecha_fin_estado := :new.fecha_inicio_estado;
        l_row.fecha_insert := sysdate;
        insert into avl_catastro.historia_predio values l_row;
    end if;

    :new.fecha_update := sysdate;
end;
/

/*
-- version antigua, incluye cambios retroactivos
-- TODO: indicar que este trigger solo aplica a cambios en datos de negocio
create or replace trigger avl_catastro.trg_update_predio before update on avl_catastro.predio
for each row
declare
    l_rol_cnp varchar2(15);
    l_fecha_modificacion date;
    l_row avl_catastro.historia_predio%rowtype;
    l_row_vigente avl_catastro.historia_predio%rowtype;
    l_cambios_historia avl_catastro.historia_predio%rowtype;
    l_count_modificaciones_posteriores integer;
    l_cambios integer;
begin
    l_rol_cnp := :old.rol_cnp;
    l_fecha_modificacion := :new.fecha_inicio_estado;

    -- se obtienen modificaciones posteriores
    -- a la que se ha ingresado
    select count(*)
      into l_count_modificaciones_posteriores
      from avl_catastro.historia_predio
     where rol_cnp = l_rol_cnp
       and fecha_inicio_estado > l_fecha_modificacion;
    
    if l_count_modificaciones_posteriores = 0 then
        -- no hay modificaciones posteriores,
        -- se registran valores actuales
        l_row.rol_cnp := l_rol_cnp;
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
          from avl_catastro.historia_predio h
         where h.rol_cnp = l_rol_cnp
           and l_fecha_modificacion between h.fecha_inicio_estado and h.fecha_fin_estado - 1/24/60/60;

        -- actualizacion fecha fin estado de historia que se achica
        update avl_catastro.historia_predio h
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

    insert into avl_catastro.historia_predio values l_row;

    if l_count_modificaciones_posteriores > 0 then
        -- hay modificaciones posteriores a la que se ha ingresado,
        -- a continuacion se provee consistencia
        for historia in (select * 
                           from avl_catastro.historia_predio h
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

            update avl_catastro.historia_predio h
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
*/
