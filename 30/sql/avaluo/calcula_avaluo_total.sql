use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_total;
drop procedure if exists avaluo30.calcula_avaluo_total_comuna;
drop procedure if exists avaluo30.calcula_avaluo_total_pais;
drop procedure if exists avaluo30.calcula_avaluo_total_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_total_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_avaluo_total_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_total_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_total') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_total');

    -- se calcula avaluo de predios compuestos
    insert into av30_simulacion.predio_avaluo(
           id_proceso,
           rol,
           tipo,
           avaluo_lineas_terreno,
           avaluo_lineas_construccion,
           avaluo_partes_terreno,
           avaluo_partes_construccion,
           avaluo_bienes_comunes_terreno,
           avaluo_bienes_comunes_construccion,
           avaluo_bienes_comunes,
           avaluo_global,
           factor_avaluo_global,
           avaluo_calc)

    select s.id,
           p.rol,
           p.tipo,
           coalesce(avl.avaluo_terreno, 0),
           coalesce(avl.avaluo_construccion_no_patronal, 0)
           + greatest(coalesce(avl.avaluo_construccion_patronal, 0)
                      - coalesce(pp.beneficio_casa_patronal, 0)
                        * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                        / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
                      0),
           avp.avaluo_terreno,
           avp.avaluo_construccion,
           avb.avaluo_terreno,
           avb.avaluo_construccion,
           avb.avaluo,
           -- p.avaluo_global,
           round(p.avaluo_global * coalesce(ipc.factor_actualizacion, 1.0)) avaluo_global,
           fag.factor_avaluo_global,

           coalesce(avl.avaluo_terreno, 0)
           + coalesce(avl.avaluo_construccion_no_patronal, 0)
           + greatest(coalesce(avl.avaluo_construccion_patronal, 0)
                      - coalesce(pp.beneficio_casa_patronal, 0)
                        * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                        / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
                      0)
           + round(coalesce(p.avaluo_global, 0) * coalesce(ipc.factor_actualizacion, 1.0)) * coalesce(fag.factor_avaluo_global, 1)
           + coalesce(avb.avaluo, 0)
           + coalesce(avp.avaluo, 0)
           
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac
            on eac.eac = s.eac  
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      left join av30_proceso.eac eab
            on eab.eac = p.eac_base
      left join av30_proceso.factor_avaluo_global fag
            on fag.id_param = s.id_param_factor_avaluo_global
           and fag.eac_base = p.eac_base
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id
           and ps.rol = p.rol
      left join av30_simulacion.predio_avaluo_lineas avl
            on avl.id_proceso = s.id
           and avl.rol = p.rol
      left join av30_simulacion.predio_avaluo_bc avb
            on avb.id_proceso = s.id
           and avb.rol = p.rol
      left join av30_simulacion.predio_avaluo_partes avp
            on avp.id_proceso = s.id
           and avp.rol = p.rol

      left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
            on ipc.moneda1 = eab.moneda
           and ipc.moneda2 = eac.moneda
      -- actualizacion valor UF a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
            on cam.moneda1 = pp.moneda_beneficio_casa_patronal
           and cam.moneda2 = eac.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = eac.moneda
           -- and camd.moneda2 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
           and camd.moneda2 = pp.moneda_beneficio_casa_patronal

     where s.id = p_id_proceso
     -- TODO: revisar!!! el group by esta malo, es insuficiente!!! pero parece que no corresponde...
     -- group by s.id,
     --       ps.rol
           ;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_total');
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_total_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- se calcula avaluo de predios compuestos
    insert into av30_simulacion.predio_avaluo(
           id_proceso,
           rol,
           tipo,
           avaluo_lineas_terreno,
           avaluo_lineas_construccion,
           avaluo_partes_terreno,
           avaluo_partes_construccion,
           avaluo_bienes_comunes_terreno,
           avaluo_bienes_comunes_construccion,
           avaluo_bienes_comunes,
           avaluo_global,
           factor_avaluo_global,
           avaluo_calc)

    select s.id,
           p.rol,
           p.tipo,
           coalesce(avl.avaluo_terreno, 0),
           coalesce(avl.avaluo_construccion_no_patronal, 0)
           + greatest(coalesce(avl.avaluo_construccion_patronal, 0)
                      - coalesce(pp.beneficio_casa_patronal, 0)
                        * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                        / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
                      0),
           avp.avaluo_terreno,
           avp.avaluo_construccion,
           avb.avaluo_terreno,
           avb.avaluo_construccion,
           avb.avaluo,
           -- p.avaluo_global,
           round(p.avaluo_global * ipc.factor_actualizacion) avaluo_global,
           fag.factor_avaluo_global,

           coalesce(avl.avaluo_terreno, 0)
           + coalesce(avl.avaluo_construccion_no_patronal, 0)
           + greatest(coalesce(avl.avaluo_construccion_patronal, 0)
                      - coalesce(pp.beneficio_casa_patronal, 0)
                        * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                        / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
                      0)
           + round(coalesce(p.avaluo_global, 0) * coalesce(ipc.factor_actualizacion, 1.0)) * coalesce(fag.factor_avaluo_global, 1)
           + coalesce(avb.avaluo, 0)
           + coalesce(avp.avaluo, 0)
           
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      left join av30_proceso.eac eab
            on eab.eac = p.eac_base
      left join av30_proceso.factor_avaluo_global fag
            on fag.id_param = s.id_param_factor_avaluo_global
           and fag.eac_base = p.eac_base
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id
           and ps.rol = p.rol
      left join av30_simulacion.predio_avaluo_lineas avl
            on avl.id_proceso = s.id
           and avl.rol = p.rol
      left join av30_simulacion.predio_avaluo_bc avb
            on avb.id_proceso = s.id
           and avb.rol = p.rol
      left join av30_simulacion.predio_avaluo_partes avp
            on avp.id_proceso = s.id
           and avp.rol = p.rol

      left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
            on ipc.moneda1 = eab.moneda
           and ipc.moneda2 = eac.moneda
      -- actualizacion valor UF a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
            on cam.moneda1 = pp.moneda_beneficio_casa_patronal
           and cam.moneda2 = eac.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = eac.moneda
           -- and camd.moneda2 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
           and camd.moneda2 = pp.moneda_beneficio_casa_patronal

     where s.id = p_id_proceso;
end;
//

delimiter ;
