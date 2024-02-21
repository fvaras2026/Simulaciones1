use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_factor_distancia_camino_pais;
drop procedure if exists avaluo30.calcula_factor_distancia_camino;
drop function if exists avaluo30.factor_distancia_camino;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_distancia_camino_pais(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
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

        call calcula_factor_distancia_camino(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_distancia_camino(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_distancia_camino') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_distancia_camino');

    -- insert para comunas de grupos particulares
    insert into av30_simulacion.predio_factor (
           id_proceso,
           rol,
           cod_factor,
           factor_calc)
    select s.id,
           p.rol,
           'RECAM',
           round(1 - rca.porcentaje_rebaja / 100, 2)
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna 
      join av30_param_suelo.tipo_camino_map tcm
            on tcm.codigo1 = p.tipo_camino
      /*
      join av30_param_suelo.comuna_grupo_comunas cgc
            on cgc.id_proceso = s.id
           and cgc.cod_comuna = p.cod_comuna            
      join av30_param_suelo.rebaja_camino rca
            on rca.id_proceso = s.id
           and rca.cod_grupo_comunas = cgc.cod_grupo_comunas
           and rca.tipo_camino = tcm.codigo2
           and rca.distancia_desde <= p.distancia_a_camino
           and (rca.distancia_hasta is null or p.distancia_a_camino < rca.distancia_hasta)
      */
      join av30_param_suelo.factor_distancia_camino_comuna cgc
            on cgc.id_factores_distancia_camino = s.id_param_factores_distancia_camino
           and cgc.cod_comuna = p.cod_comuna            
      join av30_param_suelo.factor_distancia_camino rca
            on rca.id_factores_distancia_camino = s.id_param_factores_distancia_camino
           and rca.cod_grupo_comunas = cgc.cod_grupo_comunas
           and rca.tipo_camino = tcm.codigo2
           and rca.distancia_desde <= p.distancia_a_camino
           and (rca.distancia_hasta is null or p.distancia_a_camino < rca.distancia_hasta)
     where s.id = p_id_proceso;

    -- insert datos default
    insert into av30_simulacion.predio_factor (
           id_proceso,
           rol,
           cod_factor,
           factor_calc)
    select s.id,
           p.rol,
           'RECAM',
           round(1 - rca.porcentaje_rebaja / 100, 2)
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna 
      join av30_param_suelo.tipo_camino_map tcm
            on tcm.codigo1 = p.tipo_camino
      /*
      join av30_param_suelo.rebaja_camino rca
            on rca.id_proceso = s.id
           and rca.cod_grupo_comunas is null
           and rca.tipo_camino = tcm.codigo2
           and rca.distancia_desde <= p.distancia_a_camino
           and (rca.distancia_hasta is null or p.distancia_a_camino < rca.distancia_hasta)
      left join av30_param_suelo.comuna_grupo_comunas cgc
            on cgc.id_proceso = s.id
           and cgc.cod_comuna = p.cod_comuna
      */
      join av30_param_suelo.factor_distancia_camino rca
            on rca.id_factores_distancia_camino = s.id_param_factores_distancia_camino
           and rca.cod_grupo_comunas is null
           and rca.tipo_camino = tcm.codigo2
           and rca.distancia_desde <= p.distancia_a_camino
           and (rca.distancia_hasta is null or p.distancia_a_camino < rca.distancia_hasta)
      left join av30_param_suelo.factor_distancia_camino_comuna cgc
            on cgc.id_factores_distancia_camino = s.id_param_factores_distancia_camino
           and cgc.cod_comuna = p.cod_comuna            
     where s.id = p_id_proceso
       and cgc.cod_grupo_comunas is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_distancia_camino');
end;
//

delimiter ;
