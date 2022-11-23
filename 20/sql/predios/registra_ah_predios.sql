-- Copia informacion a predio.cod_ah, para visualizacion en SAS:
--    predio.cod_ah = linea.cod_ah
--    predio.cod_ah = predio[parte].cod_ah
--    predio.cod_ah = predio[biencomun].cod_ah

use avaluo20;

delimiter ;
drop procedure if exists registra_ah_predios;
drop procedure if exists registra_ah_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure registra_ah_predios(
    p_id_proceso int
) modifies sql data
begin
    declare l_id_catastro int;    
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    select id_catastro
      into l_id_catastro
      from proceso
     where id = p_id_proceso;
  
    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call registra_ah_predios_comuna(p_id_proceso, l_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_ah_predios_comuna(
    p_id_proceso int,
    p_id_catastro int,
    p_cod_comuna_actual varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna');

    /*
    -- asocia a predio cod_ah_anterior

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah_anterior');

    update predio p
      join (
    select lc.rol,
           min(lc.cod_ah) cod_ah
      from linea lc
     where lc.id_proceso = p_id_catastro
       and lc.cod_comuna = p_cod_comuna_actual
       and lc.tipo_terreno = 1
       and lc.cod_ah is not null
     group by lc.rol) l
            on l.rol = p.rol
       set p.cod_ah_anterior = l.cod_ah
     where p.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah_anterior');

    -- asocia a predio cod_ah de linea de terreno

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah desde linea terreno');

    update predio p
      left join (
           select lt.rol,
                  min(lt.cod_ah) cod_ah
             from linea lt
            where lt.id_proceso = p_id_proceso
              and lt.cod_comuna = p_cod_comuna_actual
              and lt.tipo_terreno = 1
            group by lt.rol) t
            on t.rol = p.rol  
       set p.cod_ah = t.cod_ah
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.cod_ah is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah desde linea terreno');
    */

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah_anterior desde catastro, predio.cod_ah desde linea terreno');

    update predio p
      left join (
           select pc.rol,
                  min(lc.cod_ah) cod_ah
             from predio pc -- 
             join linea lc
                   on lc.id_proceso = pc.id_proceso
                  and lc.rol = pc.rol
                  and lc.tipo_terreno = 1
                  and lc.cod_ah is not null
            where pc.id_proceso = p_id_catastro
              and pc.cod_comuna = p_cod_comuna_actual
            group by pc.rol) la
            on la.rol = p.rol
      left join (
           select pt.rol,
                  min(lt.cod_ah) cod_ah
             from predio pt
             join linea lt
                   on lt.id_proceso = pt.id_proceso
                  and lt.rol = pt.rol
                  and lt.tipo_terreno = 1
                  and lt.cod_ah is not null
            where pt.id_proceso = p_id_proceso
              and pt.cod_comuna = p_cod_comuna_actual
            group by pt.rol) t
            on t.rol = p.rol  
       set p.cod_ah_anterior = la.cod_ah,
           p.cod_ah = t.cod_ah
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah_anterior desde catastro, predio.cod_ah desde linea terreno');

    -- asocia a predio padre cod_ah de parte (hijo)

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah desde parte');

    update predio p -- padre
      join predio h -- hijo 1 (con mayor avaluo entre hijos)
            on h.id_proceso = p_id_proceso
           and h.cod_ah is not null
           and h.tipo = 'PA'
           and h.rol_padre = p.rol
      left join predio h2 -- hijo 2, con mayor avaluo que hijo 1 (para indicar en where que no existe)
            on h2.id_proceso = p_id_proceso
           and h2.cod_ah is not null
           and h2.tipo = 'PA'
           and h2.rol_padre = p.rol
           and h2.rol != h.rol
           and (coalesce(h2.avaluo_total, 0) > coalesce(h.avaluo_total, 0) or
                (coalesce(h2.avaluo_total, 0) = coalesce(h.avaluo_total, 0) and h2.rol > h.rol)
               ) 
       set p.cod_ah = h.cod_ah
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.cod_ah is null
       and p.tipo = 'RP'
       and h2.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah desde parte');

    -- asocia a predio cod_ah de bien comun

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah desde bien comun');

    update predio p
      join bien_comun bc
            on bc.id_proceso = p_id_proceso
           and bc.rol_predio = p.rol
      join predio h -- bien comun 1 (con mayor avaluo entre bienes comunes)
            on h.id_proceso = p_id_proceso
           and h.cod_ah is not null
           and h.tipo = 'BC'
           and h.rol = bc.rol_bien_comun
      left join bien_comun bc2 -- bien comun 2 (con mayor avaluo que bien comun 1, para indicar que no existe)
            on bc2.id_proceso = p_id_proceso
           and bc2.rol_predio = p.rol
      left join predio h2
            on h2.id_proceso = p_id_proceso
           and h2.cod_ah is not null
           and h2.tipo = 'BC'
           and h2.rol = bc2.rol_bien_comun
           and h2.rol != h.rol
           and (coalesce(h2.avaluo_total * bc2.factor_prorrateo, 0) > coalesce(h.avaluo_total * bc.factor_prorrateo, 0) or
                (coalesce(h2.avaluo_total * bc2.factor_prorrateo, 0) = coalesce(h.avaluo_total * bc.factor_prorrateo, 0) and h2.rol > h.rol)
               ) 
       set p.cod_ah = h.cod_ah
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.cod_ah is null
       and p.tiene_bien_comun = 1
       and h2.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna, update predio.cod_ah desde bien comun');
    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_ah_predios_comuna');
end;
//

delimiter ;
