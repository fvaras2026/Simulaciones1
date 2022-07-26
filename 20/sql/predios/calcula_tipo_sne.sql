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
    if tarea_cerrada(p_id_proceso, '0', 'calcula_tipo_sne') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'calcula_tipo_sne');

FALTA AGREGAR CONDICIONES DE EXCLUSION!
FALTAN CASOS C Y D
FALTA SETEAR TIPO DE HIJOS Y BIENES COMUNES

    -- (a) predios no padres, hijos, ni bienes comunes (es decir, individuales)
    update predio p
      left join linea lc
            on lc.id_proceso = p.id_proceso
           and lc.rol = p.rol
           and lc.tipo_construccion = 1
           and coalesce(lc.cod_clase, '_') != 'P'
       set p.tipo_SNE = 'SNE'
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo not in ('RP', 'PA', 'BC') -- != rol padre, parte, bien comun
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and exists (select 1 
                     from linea lt
                    where lt.id_proceso = p.id_proceso
                      and lt.rol = p.rol
                      and lt.tipo_terreno = 1)
       and lc.id_proceso is null;

    -- (b) predios padre
    update predio p
       set p.tipo_SNE = 'SNE'
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo = 'RP' -- rol padre
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'

       -- tiene al menos un predio hijo con linea de terreno
       and exists (select 1
                     from predio h
                     join linea lt
                           on lt.id_proceso = p.id_proceso
                          and lt.rol = h.rol
                          and lt.tipo_terreno = 1)
                    where h.id_proceso = p.id_proceso
                      and h.rol_padre = p.rol)

       -- no tiene predios hijos sin lineas de terreno
       and not exists (select 1
                         from predio h
                         left join linea lt
                               on lt.id_proceso = p.id_proceso
                              and lt.rol = h.rol
                              and lt.tipo_terreno = 1
                        where h.id_proceso = p.id_proceso
                          and h.rol_padre = p.rol
                          and lt.id_proceso is null)

       -- no tiene predios hijos con lineas de construccion que no sean pavimento
       and not exists (select 1 
                         from predio h
                         join linea lc
                               on lc.id_proceso = p.id_proceso
                              and lc.rol = h.rol
                              and lc.tipo_construccion = 1
                              and coalesce(lc.cod_clase, '_') != 'P'
                        where h.id_proceso = p.id_proceso
                          and h.rol_padre = p.rol
                          and lt.id_proceso is null);

    call cierra_tarea(p_id_proceso, '0', 'calcula_tipo_sne');
end;
//

delimiter ;
