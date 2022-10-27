-- Copia informacion de bien comun a predio, para visualizacion en SAS:
--     predio.rol_bc = bien_comun.rol
--     predio.factor_prorrateo_bc = bien_comun.factor_prorrateo
--     predio.avaluo_bc = bien_comun.avaluo_total
--     predio.avaluo_bc_prorrateado = bien_comun.avaluo_total * bien_comun.factor_prorrateo

use avaluo20;

delimiter ;
drop procedure if exists registra_bien_comun_predios;
drop procedure if exists registra_bien_comun_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure registra_bien_comun_predios(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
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

        call registra_bien_comun_predios_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_bien_comun_predios_comuna(
    p_id_proceso int,
    p_cod_comuna_actual varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, bc 1');

    -- bc1
    update predio p
      join bien_comun bc
            on bc.id_proceso = p_id_proceso
           and bc.rol_predio = p.rol
      join predio h
            on h.id_proceso = p_id_proceso
           and h.tipo = 'BC'
           and h.rol = bc.rol_bien_comun
      left join bien_comun bc0
            on bc0.id_proceso = p_id_proceso
           and bc0.rol_predio = p.rol
      left join predio h0
            on h0.id_proceso = p_id_proceso
           and h0.tipo = 'BC'
           and h0.rol = bc0.rol_bien_comun
           and h0.rol < h.rol
       set p.rol_bc_1 = bc.rol_bien_comun,
           p.factor_prorrateo_bc_1 = bc.factor_prorrateo,
           p.avaluo_bc_1 = h.avaluo_total,
           p.avaluo_bc_prorrateado_1 = h.avaluo_total * bc.factor_prorrateo
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tiene_bien_comun = 1
       and h0.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, bc 1');

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, bc 2');

    -- bc2
    update predio p
      join bien_comun bc2
            on bc2.id_proceso = p_id_proceso
           and bc2.rol_predio = p.rol
      join predio h2
            on h2.id_proceso = p_id_proceso
           and h2.tipo = 'BC'
           and h2.rol = bc2.rol_bien_comun
      join bien_comun bc1
            on bc1.id_proceso = p_id_proceso
           and bc1.rol_predio = p.rol
      join predio h1
            on h1.id_proceso = p_id_proceso
           and h1.tipo = 'BC'
           and h1.rol = bc1.rol_bien_comun
           and h1.rol < h2.rol
       set p.rol_bc_2 = bc2.rol_bien_comun,
           p.factor_prorrateo_bc_2 = bc2.factor_prorrateo,
           p.avaluo_bc_2 = h2.avaluo_total,
           p.avaluo_bc_prorrateado_2 = h2.avaluo_total * bc2.factor_prorrateo
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.tiene_bien_comun = 1;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, bc 2');

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, unidades bc 1');

    -- bc1
    update predio p
      join (
    select bc.rol_bien_comun,
           count(*) cnt
	  from bien_comun bc
     where bc.id_proceso = p_id_proceso
     group by bc.rol_bien_comun) b
            on b.rol_bien_comun = p.rol_bc_1
       set p.unidades_bc_1 = b.cnt
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.rol_bc_1 is not null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, unidades bc 1');

    call inicia_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, unidades bc 2');

    -- bc2
    update predio p
      join (
    select bc.rol_bien_comun,
           count(*) cnt
	  from bien_comun bc
     where bc.id_proceso = p_id_proceso
     group by bc.rol_bien_comun) b
            on b.rol_bien_comun = p.rol_bc_2
       set p.unidades_bc_2 = b.cnt
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_actual
       and p.rol_bc_2 is not null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna, unidades bc 2');

    call cierra_tarea(p_id_proceso, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna');
end;
//

delimiter ;
