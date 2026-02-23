delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_hijos;
drop procedure if exists avaluo30.calcula_avaluo_hijos_comuna;
drop procedure if exists avaluo30.calcula_avaluo_hijos_pais;
drop procedure if exists avaluo30.calcula_avaluo_hijos_todo;

-- antiguo
drop procedure if exists avaluo30.calcula_avaluo_partes;
drop procedure if exists avaluo30.calcula_avaluo_partes_pais;
drop procedure if exists avaluo30.calcula_avaluo_partes_todo;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_hijos_pais(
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

        call avaluo30.calcula_avaluo_hijos_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_hijos_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_hijos') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_hijos');

    -- se calcula avaluo de predios compuestos 
    -- TODO: revisar manejo de beneficio casa patronal en predios compuestos, 
    --       es posible que primero haya que agregar totales a nivel del predio compuesto, 
    --       y luego aplicar el beneficio; es decir, no aplicar el beneficio en partes 
    --       como esta programado actualmente
    insert into av30_simulacion.predio_avaluo_partes(
           id_proceso,
           rol,
           avaluo_terreno,
           avaluo_construccion)
    select s.id,
           pp.rol,
           sum(av.avaluo_terreno),
           sum(coalesce(av.avaluo_construccion_no_patronal, 0)
               + greatest(coalesce(av.avaluo_construccion_patronal, 0)
                          - coalesce(pp.beneficio_casa_patronal, 0)
                            * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                            / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
                          0))
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_catastro.predio pp
            on pp.id_catastro = s.id_catastro
           and pp.cod_comuna = p_cod_comuna
           and pp.tipo = 'RP' -- para evitar errores en catastro
      join av30_catastro.predio ph
            on ph.id_catastro = s.id_catastro
           and ph.rol_padre = pp.rol
           and ph.tipo = 'PA'
      join av30_simulacion.predio_avaluo_lineas av
            on av.id_proceso = s.id
           and av.rol = ph.rol

      -- actualizacion valor UF a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
            on cam.moneda1 = pp.moneda_beneficio_casa_patronal
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
           and camd.moneda2 = pp.moneda_beneficio_casa_patronal

     where s.id = p_id_proceso
     group by s.id,
           pp.rol;

    call avaluo30.cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_hijos');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_hijos_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_simulacion.predio_avaluo_partes(
           id_proceso,
           rol,
           avaluo_terreno,
           avaluo_construccion)
    select s.id,
           pp.rol,
           sum(av.avaluo_terreno),
           sum(coalesce(av.avaluo_construccion_no_patronal, 0)
               + greatest(coalesce(av.avaluo_construccion_patronal, 0)
                          - coalesce(pp.beneficio_casa_patronal, 0)
                            * coalesce(cam.factor_actualizacion, 1)   -- ajuste hacia adelante
                            / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
                          0))
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_catastro.predio pp
            on pp.id_catastro = s.id_catastro
           and pp.tipo = 'RP' -- para evitar errores en catastro
      join av30_catastro.predio ph
            on ph.id_catastro = s.id_catastro
           and ph.rol_padre = pp.rol
           and ph.tipo = 'PA'
      join av30_simulacion.predio_avaluo_lineas av
            on av.id_proceso = s.id
           and av.rol = ph.rol
      -- actualizacion valor UF a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
            on cam.moneda1 = pp.moneda_beneficio_casa_patronal
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = case when pp.beneficio_casa_patronal is not null then pp.moneda_beneficio_casa_patronal else s.moneda_construccion end
           and camd.moneda2 = pp.moneda_beneficio_casa_patronal
     where s.id = p_id_proceso
     group by s.id,
           pp.rol;
end;
//

delimiter ;
