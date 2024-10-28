create or replace package body avl_catastro.predio_pkg as
    
procedure update_predio_retroactivo(
    p_rol_cnp                  varchar2,
    p_fecha_modificacion       date,
    p_cod_comuna_actual        varchar2 default null,
    p_manzana_actual           varchar2 default null,
    p_predio_actual            varchar2 default null,
    p_rol_cnp_padre            varchar2 default null,
    p_tipo                     varchar2 default null,
    p_tipo_sne                 varchar2 default null,
    p_tipo_camino              varchar2 default null,
    p_distancia_a_camino       number   default null,
    p_tiene_bien_comun         number   default null,
    p_cod_destino              varchar2 default null,
    p_cod_ubicacion            varchar2 default null,
    p_superficie               number   default null,
    p_superficie_terreno       number   default null,
    p_superficie_construccion  number   default null,
    p_superficie_hijos         number   default null,
    p_volumen_construccion     number   default null,
    p_piso_maximo              number   default null,
    p_otro                     varchar2 default null,
    p_tipo_abandono            varchar2 default null,
    p_anulacion_sobretasa      varchar2 default null,
    p_inicio_periodo_sobretasa number   default null,
    p_fin_periodo_sobretasa    number   default null,
    p_fecha_inicio_vigencia    date     default null,
    p_fecha_fin_vigencia       date     default null
) as
    l_row_historia_vigente avl_catastro.historia_predio%rowtype;
    l_row_historia avl_catastro.historia_predio%rowtype;
    l_cambios integer;
    l_modificando_destino integer;
    l_modificando_otro integer;
    l_modificando_superficie integer;
    l_modificando_ubicacion integer;
begin
    -- se obtienen valores vigentes al momento de la modificacion
    -- (primera modificacion con fecha_fin_estado > fecha de esta modificacion)
    select *
      into l_row_historia_vigente
      from avl_catastro.historia_predio h
     where h.rol_cnp = p_rol_cnp
       and h.fecha_inicio_estado <= p_fecha_modificacion
       and p_fecha_modificacion < h.fecha_fin_estado;

    l_row_historia := l_row_historia_vigente;

    -- sobre los valores vigentes, se modifican los datos que cambiaron
    -- (por ahora, ubicacion, destino, superficie y otro)
    l_cambios := 0;
    if p_cod_ubicacion is not null and p_cod_ubicacion <> coalesce(l_row_historia.cod_ubicacion, '_') then 
        l_row_historia.cod_ubicacion := p_cod_ubicacion; 
        l_cambios := l_cambios + 1;
    end if;
    if p_cod_destino is not null and p_cod_destino <> coalesce(l_row_historia.cod_destino, '_') then 
        l_row_historia.cod_destino := p_cod_destino; 
        l_cambios := l_cambios + 1;
    end if;
    if p_superficie is not null and p_superficie <> coalesce(l_row_historia.superficie, -1) then 
        l_row_historia.superficie := p_superficie; 
        l_cambios := l_cambios + 1;
    end if;
    if p_otro is not null and p_otro <> coalesce(l_row_historia.otro, '_') then 
        l_row_historia.otro := p_otro; 
        l_cambios := l_cambios + 1;
    end if;
    -- ...

    -- se procesan cambios si alguna columna se ha modificado
    if l_cambios > 0 then
        -- actualizacion fecha fin estado de registro historia vigente, que se achica
        update avl_catastro.historia_predio h
           set h.fecha_fin_estado = p_fecha_modificacion,
               h.fecha_update = sysdate
         where h.rol_cnp = p_rol_cnp
           and h.fecha_inicio_estado <= p_fecha_modificacion
           and p_fecha_modificacion < h.fecha_fin_estado;

        -- se inserta nuevo registro de historia,
        -- con valores vigentes al momento de la modificacion + cambios
        l_row_historia.fecha_insert := sysdate;
        l_row_historia.fecha_inicio_estado := p_fecha_modificacion;
        insert into avl_catastro.historia_predio values l_row_historia;

        for historia in (select * 
                           from avl_catastro.historia_predio h
                          where h.rol_cnp = p_rol_cnp
                            and p_fecha_modificacion < h.fecha_inicio_estado
                            -- se omiten registros historicos no vigentes
                            -- (en ellos, fecha_inicio = fecha_fin)
                            and h.fecha_inicio_estado < h.fecha_fin_estado
                          order by h.fecha_inicio_estado,
                                h.fecha_fin_estado,
                                h.fecha_insert)
        loop
            l_cambios := 0;

            if -- el usuario registro un cambio en columna 'cod_destino'
               p_cod_destino is not null and
               p_cod_destino <> coalesce(historia.cod_destino, '_') and
               -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.cod_destino, '_') = coalesce(l_row_historia_vigente.cod_destino, '_') and
               -- esta columna se mantiene en el ciclo de cambios
               l_modificando_destino is null
            then 
                historia.cod_destino := p_cod_destino; 
                l_cambios := l_cambios + 1;
            else
                l_modificando_destino := 0;
            end if;

            if -- el usuario registro un cambio en columna 'cod_ubicacion'
               p_cod_ubicacion is not null and
               p_cod_ubicacion <> coalesce(historia.cod_ubicacion, '_') and
               -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.cod_ubicacion, '_') = coalesce(l_row_historia_vigente.cod_ubicacion, '_') and
               -- esta columna se mantiene en el ciclo de cambios
               l_modificando_ubicacion is null
            then 
                historia.cod_ubicacion := p_cod_ubicacion; 
                l_cambios := l_cambios + 1;
            else
                l_modificando_ubicacion := 0;
            end if;

            if -- el usuario registro un cambio en columna 'otro'
               p_otro is not null and
               p_otro <> coalesce(historia.otro, '_') and
               -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.otro, '_') = coalesce(l_row_historia_vigente.otro, '_') and
               -- esta columna se mantiene en el ciclo de cambios
               l_modificando_otro is null
            then 
                historia.otro := p_otro; 
                l_cambios := l_cambios + 1;
            else
                l_modificando_otro := 0;
            end if;

            if -- el usuario registro un cambio en columna 'superficie'
               p_superficie is not null and
               p_superficie <> coalesce(historia.superficie, -1) and
               -- el registro 'historia' no tiene cambios respecto al vigente para esta columna
               coalesce(historia.superficie, -1) = coalesce(l_row_historia_vigente.superficie, -1) and
               -- esta columna se mantiene en el ciclo de cambios
               l_modificando_superficie is null
            then 
                historia.superficie := p_superficie; 
                l_cambios := l_cambios + 1;
            else
                l_modificando_superficie := 0;
            end if;

            exit when l_cambios = 0;

            -- actualizamos registro existente, fecha_inicio_estado = fecha_fin_estado,
            -- es decir, pasa a ser un periodo vacio
            update avl_catastro.historia_predio
               set fecha_fin_estado_original = fecha_fin_estado,
                   fecha_fin_estado = fecha_inicio_estado,
                   fecha_update = sysdate
             where rol_cnp = historia.rol_cnp and
                   fecha_inicio_estado = historia.fecha_inicio_estado and
                   fecha_insert = historia.fecha_insert; 

            -- agregamos nuevo periodo, con valores nuevos (se asignaron en la iteracion)
            historia.fecha_insert := sysdate;
            insert into avl_catastro.historia_predio values historia;
        end loop;
        
        -- se actualiza predio con parametros no null
        -- que no han tenido cambios posteriores,
        -- antes de este
        if l_cambios > 0 then
            update avl_catastro.predio p
               set cod_destino = 
                       case when l_modificando_destino is null 
                            then p_cod_destino
                            else cod_destino
                       end,
                   cod_ubicacion = 
                       case when l_modificando_ubicacion is null 
                            then p_cod_ubicacion
                            else cod_ubicacion
                       end,
                   otro = 
                       case when l_modificando_otro is null 
                            then p_otro
                            else otro
                       end,
                   superficie = 
                       case when l_modificando_superficie is null 
                            then p_superficie
                            else superficie
                       end,
                   fecha_update = sysdate 
             where p.rol_cnp = p_rol_cnp
               and ((p_cod_destino is not null and
                     p_cod_destino <> coalesce(p.cod_destino, '_') and
                     coalesce(p.cod_destino, '_') = coalesce(l_row_historia_vigente.cod_destino, '_') and
                     l_modificando_destino is null)
                    or 
                    (p_cod_ubicacion is not null and
                     p_cod_ubicacion <> coalesce(p.cod_ubicacion, '_') and
                     coalesce(p.cod_ubicacion, '_') = coalesce(l_row_historia_vigente.cod_ubicacion, '_') and
                     l_modificando_ubicacion is null)
                    or 
                    (p_otro is not null and
                     p_otro <> coalesce(p.otro, '_') and
                     coalesce(p.otro, '_') = coalesce(l_row_historia_vigente.otro, '_') and
                     l_modificando_otro is null)
                    or 
                    (p_superficie is not null and
                     p_superficie <> coalesce(p.superficie, -1) and
                     coalesce(p.superficie, -1) = coalesce(l_row_historia_vigente.superficie, -1) and
                     l_modificando_superficie is null)
                   );
        end if; 
    end if;
end update_predio_retroactivo;

end predio_pkg;
/
