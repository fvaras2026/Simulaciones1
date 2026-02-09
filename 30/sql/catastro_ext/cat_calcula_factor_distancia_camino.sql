use avaluo30;

delimiter ;
drop procedure if exists avaluo30.cat_calcula_factor_distancia_camino_pais;
drop procedure if exists avaluo30.cat_calcula_factor_distancia_camino;
drop function if exists avaluo30.cat_factor_distancia_camino;

delimiter //

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_factor_distancia_camino_pais(
    p_id_catastro int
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

        call avaluo30.cat_calcula_factor_distancia_camino(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_factor_distancia_camino(
    p_id_catastro int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_factor_distancia_camino') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_factor_distancia_camino');
    -- insert para comunas de grupos particulares
    insert into av30_catastro_ext.predio_factor (
           id_catastro,
           rol,
           cod_factor,
           factor_calc)
    select c.id,
           p.rol,
           'RECAM',
           round(1 - rca.porcentaje_rebaja / 100, 2)
      from av30_catastro.catastro c
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna 
      join av30_catastro_ext.predio_avaluo_exento_recalc per
            on per.id_catastro = c.id
           and per.rol = p.rol
      join av30_param_suelo.tipo_camino_map tcm
            on tcm.codigo1 = p.tipo_camino
      join av30_proceso.param_compuesto pdc
            on pdc.eac = c.eac
           and pdc.nombre = 'factor_distancia_camino'
           and pdc.activo = 1
      join av30_param_suelo.factor_distancia_camino_comuna cgc
            on cgc.id_param = pdc.id
           and cgc.cod_comuna = p.cod_comuna            
      join av30_param_suelo.factor_distancia_camino rca
            on rca.id_param = pdc.id
           and rca.cod_grupo_comunas = cgc.cod_grupo_comunas
           and rca.tipo_camino = tcm.codigo2
           and rca.distancia_desde <= p.distancia_a_camino
           and (rca.distancia_hasta is null or p.distancia_a_camino < rca.distancia_hasta)
     where c.id = p_id_catastro;

    -- insert datos default
    insert into av30_catastro_ext.predio_factor (
           id_catastro,
           rol,
           cod_factor,
           factor_calc)
    select c.id,
           p.rol,
           'RECAM',
           round(1 - rca.porcentaje_rebaja / 100, 2)
      from av30_catastro.catastro c
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna 
      join av30_catastro_ext.predio_avaluo_exento_recalc per
            on per.id_catastro = c.id
           and per.rol = p.rol
      join av30_param_suelo.tipo_camino_map tcm
            on tcm.codigo1 = p.tipo_camino
      join av30_proceso.param_compuesto pdc
            on pdc.eac = c.eac
           and pdc.nombre = 'factor_distancia_camino'
           and pdc.activo = 1
      join av30_param_suelo.factor_distancia_camino rca
            on rca.id_param = pdc.id
           and rca.cod_grupo_comunas is null
           and rca.tipo_camino = tcm.codigo2
           and rca.distancia_desde <= p.distancia_a_camino
           and (rca.distancia_hasta is null or p.distancia_a_camino < rca.distancia_hasta)
      left join av30_param_suelo.factor_distancia_camino_comuna cgc
            on cgc.id_param = pdc.id
           and cgc.cod_comuna = p.cod_comuna            
     where c.id = p_id_catastro
       and cgc.cod_grupo_comunas is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_factor_distancia_camino');
end;
//

delimiter ;
