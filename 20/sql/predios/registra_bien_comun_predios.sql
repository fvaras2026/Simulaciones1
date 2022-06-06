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
    p_id_simulacion int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call registra_bien_comun_predios_comuna(p_id_simulacion, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_bien_comun_predios_comuna(
    p_id_simulacion int,
    p_cod_comuna_actual varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna');

    update predio p
      join bien_comun bc
            on bc.id_simulacion = p_id_simulacion
           and bc.rol_predio = p.rol
      join predio h
            on h.id_simulacion = p_id_simulacion
           and h.tipo = 'BC'
           and h.rol = bc.rol_bien_comun
      left join bien_comun bc2
            on bc2.id_simulacion = p_id_simulacion
           and bc2.rol_predio = p.rol
      left join predio h2
            on h2.id_simulacion = p_id_simulacion
           and h2.tipo = 'BC'
           and h2.rol = bc2.rol_bien_comun
           and h2.rol != h.rol
           and (coalesce(h2.avaluo_total * bc2.factor_prorrateo, 0) > coalesce(h.avaluo_total * bc.factor_prorrateo, 0) or
                (coalesce(h2.avaluo_total * bc2.factor_prorrateo, 0) = coalesce(h.avaluo_total * bc.factor_prorrateo, 0) and h2.rol > h.rol)
               ) 
       set p.rol_bc = bc.rol_bien_comun,
           p.factor_prorrateo_bc = bc.factor_prorrateo,
           p.avaluo_bc = h.avaluo_total,
           p.avaluo_bc_prorrateado = h.avaluo_total * bc.factor_prorrateo
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna_actual
       and p.tiene_bien_comun = 1
       and h2.rol is null;

    insert into log(id_simulacion, texto) 
    values(p_id_simulacion, concat('registra_bien_comun_predios_comuna, comuna ', p_cod_comuna_actual, ' registrada'));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna_actual, 'registra_bien_comun_predios_comuna');
end;
//

delimiter ;
