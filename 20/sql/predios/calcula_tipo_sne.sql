use avaluo20;

delimiter ;
drop procedure if exists calcula_tipo_sne;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_tipo_sne(
    p_id_proceso int,
    p_cod_comuna_actual varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna_actual, 'calcula_tipo_sne') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'calcula_tipo_sne');

    -- (a) predios no padres, hijos, ni bienes comunes (es decir, individuales)
    --     sin lineas de construccion salvo pavimento
    update predio p
       set p.tipo_sne = 'SNE'
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo not in ('RP', 'PA', 'BC') -- != rol padre, parte, bien comun
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and exists (
           select 1 
             from linea lt
            where lt.id_proceso = p.id_proceso
              and lt.rol = p.rol
              and lt.tipo_terreno = 1)
       and not exists (
           select 1 
             from linea lc
            where lc.id_proceso = p.id_proceso
              and lc.rol = p.rol
              and lc.tipo_construccion = 1
              and coalesce(lc.cod_clase, '_') != 'P');

    -- (b.1) predios padre sin lineas de construccion salvo pavimento
    update predio p
      left join predio h
            on h.id_proceso = p.id_proceso
           and h.tipo = 'PA'
           and h.rol_padre = p.rol
           and exists (select 1
                         from linea lc
                        where lc.id_proceso = p.id_proceso
                          and lc.rol = h.rol
                          and lc.tipo_construccion = 1
                          and coalesce(lc.cod_clase, '_') != 'P')
       set p.tipo_sne = 'SNE'
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo = 'RP' -- rol padre
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and h.id_proceso is null;

    -- (b.2) se descartan predios padre con algun hijo sin terreno
    update predio p
      join predio h
            on h.id_proceso = p.id_proceso
           and h.tipo = 'PA'
           and h.rol_padre = p.rol
           and not exists (select 1
                             from linea lt
                            where lt.id_proceso = p.id_proceso
                              and lt.rol = h.rol
                              and lt.tipo_terreno = 1)
       set p.tipo_sne = null
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo = 'RP' -- rol padre
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and p.tipo_sne = 'SNE';

    -- (c) predios "no hijos" con marcas
    update predio p
      join proceso pr
            on pr.id = p.id_proceso
      join eac
            on eac.eac = pr.eac
       set p.tipo_sne = case when p.tipo_abandono = 'A' then 'PA' else 'PL' end
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo in ('RI', 'RP')
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and p.tipo_abandono in ('A', 'P')
       and (coalesce(p.fin_periodo, 0) = 0 or p.fin_periodo > eac.ano * 10);

    -- (d) marca de bienes comunes asociados a predios SNE
    update predio p
      join bien_comun bc
            on bc.id_proceso = p_id_proceso
           and bc.rol_predio = p.rol
      join predio pbc
            on pbc.id_proceso = p_id_proceso
           and pbc.tipo = 'BC' 
           and pbc.rol = bc.rol_bien_comun
       set pbc.tipo_sne = p.tipo_sne
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tiene_bien_comun = 1
       and p.tipo_sne is not null;
    
    -- (e) marca de hijos asociados a padres SNE
    update predio p
      join predio pa
            on pa.id_proceso = p_id_proceso
           and pa.tipo = 'PA' 
           and pa.rol_padre = p.rol
       set pa.tipo_sne = p.tipo_sne
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo = 'RP'
       and p.tipo_sne is not null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'calcula_tipo_sne');
end;
//

delimiter ;
