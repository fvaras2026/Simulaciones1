use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_construccion_ml;
drop procedure if exists avaluo30.calcula_avaluo_construccion_ml_comuna;
drop procedure if exists avaluo30.calcula_avaluo_construccion_ml_pais;
drop procedure if exists avaluo30.calcula_avaluo_construccion_ml_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_construccion_ml_pais(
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

        call calcula_avaluo_construccion_ml_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create procedure calcula_avaluo_construccion_ml_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    declare l_usa_ml_construccion int;
    declare l_id_param_coef_construccion_ml int;

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion_ml') then
        leave proc_label;
    end if;

    -- verificamos que los parametros indiquen procesamiento ML para construccion
    select s.usa_ml_construccion,
           s.id_param_coef_construccion_ml
      into l_usa_ml_construccion,
           l_id_param_coef_construccion_ml
      from av30_proceso.proceso s
     where s.id = p_id_proceso;

    if coalesce(l_usa_ml_construccion, 0) = 0 or l_id_param_coef_construccion_ml is null then
        leave proc_label;
    end if;

    -- verificamos que el catastro incluya piso calculado
    if not exists (
        select 1
          from av30_proceso.proceso s
          join av30_catastro.predio p 
                on p.id_catastro = s.id_catastro 
               and p._piso_maximo_calculado is not null
         where s.id = p_id_proceso
    ) then
        signal sqlstate '45001' 
           set message_text = 'no se ha calculado piso maximo para el catastro indicado';
    end if;

    -- verificamos que el catastro incluya numero de unidades en BC
    if not exists (
        select 1
          from av30_proceso.proceso s
          join av30_catastro_ext.unidades_bc u
                on u.id_catastro = s.id_catastro 
         where s.id = p_id_proceso
    ) then
        signal sqlstate '45001' 
           set message_text = 'no se ha calculado numero de unidades en BC para el catastro indicado';
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion_ml');

    insert into av30_simulacion.linea_construccion_ml(
           id_proceso,
           rol,
           num_linea,
           -- variables ML
           calidad,
           calidad_dummy,
           dest_bodega_habitacional,
           dest_comercio,
           dest_equipamiento,
           dest_estacionamiento,
           dest_habitacional,
           dest_oficina,
           dest_productivo,
           dest_otros,
           zona_norte,
           zona_centro,
           zona_sur,
           zona_austral,
           cons_0_1979,
           cons_1980_1999,
           cons_2000_2009,
           cons_2010_,
           num_pisos,
           unidades_en_bc,
           mtrl_acero,
           mtrl_adobe,
           mtrl_albanileria,
           mtrl_hormigon,
           mtrl_madera,
           mtrl_prefabricado
           -- mtrl_otros
    )
    select s.id,
           p.rol,
           l.num_linea,
           -- variables ML
           case when l.calidad > 0 then 6 - l.calidad else 0 end,
           case when l.calidad = 0 then 1 else 0 end,
           case when d.cod_destino_ml = 'B'                then 1 else 0 end, -- bodega habitacional
           case when d.cod_destino_ml = 'C'                then 1 else 0 end, -- comercio
           case when d.cod_destino_ml = 'E'                then 1 else 0 end, -- equipamiento
           case when d.cod_destino_ml = 'Z'                then 1 else 0 end, -- estacionamiento
           case when d.cod_destino_ml = 'H'                then 1 else 0 end, -- habitacional
           case when d.cod_destino_ml = 'O'                then 1 else 0 end, -- oficina
           case when d.cod_destino_ml = 'P'                then 1 else 0 end, -- productivo
           case when coalesce(d.cod_destino_ml, '*') = '*' then 1 else 0 end, -- otros
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'N' then 1 else 0 end, -- norte
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'C' then 1 else 0 end, -- centro, no RM
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'S' then 1 else 0 end, -- sur
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'A' then 1 else 0 end, -- austral
           /*
           case when l.ano_construccion < 1980                then 1 else 0 end, --    0 - 1979
           case when l.ano_construccion between 1980 and 1999 then 1 else 0 end, -- 1980 - 1999
           case when l.ano_construccion between 2000 and 2009 then 1 else 0 end, -- 2000 - 2009
           case when l.ano_construccion >= 2010               then 1 else 0 end, -- 2010 - ...
           */
           case when l.ano_construccion between    1 and 1980 then 1 else 0 end, --    1 - 1979
           case when l.ano_construccion between 1981 and 2000 then 1 else 0 end, -- 1980 - 1999
           case when l.ano_construccion between 2001 and 2010 then 1 else 0 end, -- 2000 - 2009
           case when l.ano_construccion > 2010                then 1 else 0 end, -- 2010 - ...
           -- 25/02/2026: comento siguiente linea y usamos piso maximo 1
           coalesce(p._piso_maximo_calculado, 1),    -- TODO: confirmar
           -- 1, -- TODO: reponer linea de arriba
           -- coalesce(p.piso_maximo, 1),  -- TODO: confirmar
           -- l.numero_piso,               -- TODO: confirmar
           -- 25/02/2026: comento siguiente linea y usamos num unidades 1
           coalesce(ubc.num_unidades, 1),
           -- 1, -- TODO: reponer linea de arriba
           case when cc.cod_clase_ml = 'AC' then 1 else 0 end, -- acero
           case when cc.cod_clase_ml = 'AD' then 1 else 0 end, -- adobe
           case when cc.cod_clase_ml = 'AL' then 1 else 0 end, -- albanileria
           case when cc.cod_clase_ml = 'HO' then 1 else 0 end, -- hormigon
           case when cc.cod_clase_ml = 'MA' then 1 else 0 end, -- madera
           case when cc.cod_clase_ml = 'PR' then 1 else 0 end  -- prefabricado
           -- case when cc.cod_clase_ml = '*'  then 1 else 0 end -- otros
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      left join av30_catastro_ext.unidades_bc ubc
            on ubc.id_catastro = s.id_catastro 
           and ubc.rol = p.rol
      join av30_general.comuna cm
            on cm.codigo = p.cod_comuna
      left join av30_param_construccion.zona_ml z 
            on z.cod_direccion_regional = cm.cod_direccion_regional 
           and z.cod_comuna = p.cod_comuna 
      left join av30_param_construccion.zona_ml z_dr 
            on z_dr.cod_direccion_regional = cm.cod_direccion_regional 
           and z_dr.cod_comuna = '*'
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_construccion = 1
           -- and l.ano_construccion > 0 -- TODO: confirmar
           -- and l.numero_piso > 0      -- TODO: confirmar
      left join av30_param_construccion.clase_construccion_ml cc
            on cc.cod_clase = l.cod_clase
      left join av30_param_construccion.destino_ml d 
            /*
            on d.cod_destino = case when coalesce(l.cod_destino, p.cod_destino) = 'L' and l.superficie > 10
                                   then 'LL'
                                   else coalesce(l.cod_destino, p.cod_destino)
                               end
            */
            on d.cod_destino = case when p.cod_destino = 'L' and l.superficie > 10
                                   then 'LL'
                                   else p.cod_destino
                               end
     where s.id = p_id_proceso; 

    insert into av30_simulacion.linea_construccion_calc_ml(
           id_proceso,
           rol,
           num_linea,
           clase,
           result_cls,
           result_avl
    )
    select s.id,
           p.rol,
           l.num_linea,
           ca.clase,
           -- eval funcion clasificacion
           ca.cls_calidad * l.calidad
           + ca.cls_calidad_dummy * l.calidad_dummy
           + ca.cls_dest_bodega_habitacional * l.dest_bodega_habitacional
           + ca.cls_dest_comercio * l.dest_comercio
           + ca.cls_dest_equipamiento * l.dest_equipamiento
           + ca.cls_dest_estacionamiento * l.dest_estacionamiento
           + ca.cls_dest_habitacional * l.dest_habitacional
           + ca.cls_dest_oficina * l.dest_oficina
           + ca.cls_dest_otros * l.dest_otros
           + ca.cls_dest_productivo * l.dest_productivo
           + ca.cls_zona_austral * l.zona_austral
           + ca.cls_zona_centro * l.zona_centro
           + ca.cls_zona_norte * l.zona_norte
           + ca.cls_zona_sur * l.zona_sur
           + ca.cls_cons_0_1979 * l.cons_0_1979
           + ca.cls_cons_1980_1999 * l.cons_1980_1999
           + ca.cls_cons_2000_2009 * l.cons_2000_2009
           + ca.cls_cons_2010_ * l.cons_2010_
           + ca.cls_num_pisos * l.num_pisos
           + ca.cls_unidades_en_bc * l.unidades_en_bc,
           -- eval funcion avaluo
           ca.avl_intercepto
           + ca.avl_calidad * l.calidad
           + ca.avl_mtrl_acero * l.mtrl_acero
           + ca.avl_mtrl_adobe * l.mtrl_adobe
           + ca.avl_mtrl_albanileria * l.mtrl_albanileria
           + ca.avl_mtrl_hormigon * l.mtrl_hormigon
           + ca.avl_mtrl_madera * l.mtrl_madera
           + ca.avl_mtrl_prefabricado * l.mtrl_prefabricado
           + ca.avl_num_pisos * l.num_pisos
           + ca.avl_unidades_en_bc * l.unidades_en_bc
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      join av30_simulacion.linea_construccion_ml l
            on l.id_proceso = s.id_avaluo 
           and l.rol = p.rol
      join av30_param_construccion.coef_construccion_ml ca
            on ca.id_param = s.id_param_coef_construccion_ml
     where s.id = p_id_proceso 
       and l.calidad between 1 and 5
       and l.dest_bodega_habitacional
           + l.dest_comercio
           + l.dest_equipamiento
           + l.dest_estacionamiento
           + l.dest_habitacional
           + l.dest_oficina
           + l.dest_otros
           + l.dest_productivo
           = 1
       and l.cons_0_1979
           + l.cons_1980_1999
           + l.cons_2000_2009
           + l.cons_2010_
           = 1
       and l.mtrl_acero
           + l.mtrl_adobe
           + l.mtrl_albanileria
           + l.mtrl_hormigon
           + l.mtrl_madera
           + l.mtrl_prefabricado
           = 1
       -- and l.num_pisos > 0
           ;

    insert into av30_simulacion.linea_construccion_valor_unitario_ml(
           id_proceso,
           rol,
           num_linea,
           prb_clase1,
           prb_clase2,
           avl_clase1,
           avl_clase2,
           valor_unitario
    )
    select s.id,
           l1.rol,
           l1.num_linea,
           exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) 
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             as p1,
           exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls))
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             as p2,
           l1.result_avl,
           l2.result_avl,
           exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) 
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             * l1.result_avl
             +
             exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)) 
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             * l2.result_avl
             as valor_unitario
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      join av30_simulacion.linea_construccion_calc_ml l1
            on l1.id_proceso = s.id_avaluo 
           and l1.rol = p.rol
           and l1.clase = 1
      join av30_simulacion.linea_construccion_calc_ml l2
            on l2.id_proceso = s.id_avaluo 
           and l2.rol = p.rol
           and l2.num_linea = l1.num_linea
           and l2.clase = 2
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo_ml(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,
           valor_unitario,
           avaluo)
    select s.id,
           l.rol,
           l.tipo,
           l.num_linea,
           l.superficie,
           round(v.valor_unitario * uf.valor * coalesce(pp.factor_construccion, 1)),
           round(round(v.valor_unitario * uf.valor * coalesce(pp.factor_construccion, 1))
               * l.superficie 
               -- * coalesce(c.factor_comuna, 1) -- TODO: reponer, se elimina por config!
               * coalesce(c.factor_condicion, 1)
               * coalesce(c.factor_depreciacion, 1)
               * coalesce(c.factor_otros, 1)
           )
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_general.uf uf 
            on uf.semestre = pp.moneda_simulacion
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_construccion = 1
      join av30_simulacion.linea_construccion_valor_unitario_ml v
            on v.id_proceso = s.id_avaluo
           and v.rol = p.rol
           and v.num_linea = l.num_linea
      join av30_simulacion.linea_construccion c
            on c.id_proceso = s.id_avaluo
           and c.rol = p.rol
           and c.num_linea = l.num_linea
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion_ml');
end;
//

-- TODO: adaptar a ML!
create procedure calcula_avaluo_construccion_ml_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_usa_ml_construccion int;
    declare l_id_param_coef_construccion_ml int;

    -- verificamos que los parametros indiquen procesamiento ML para construccion
    select s.usa_ml_construccion,
           s.id_param_coef_construccion_ml
      into l_usa_ml_construccion,
           l_id_param_coef_construccion_ml
      from av30_proceso.proceso s
     where s.id = p_id_proceso;

    if coalesce(l_usa_ml_construccion, 0) = 0 or l_id_param_coef_construccion_ml is null then
        leave proc_label;
    end if;

    -- verificamos que el catastro incluya piso calculado
    if not exists (
        select 1
          from av30_proceso.proceso s
          join av30_catastro.predio p 
                on p.id_catastro = s.id_catastro 
               and p._piso_maximo_calculado is not null
         where s.id = p_id_proceso
    ) then
        signal sqlstate '45001' 
           set message_text = 'no se ha calculado piso maximo para el catastro indicado';
    end if;

    -- verificamos que el catastro incluya numero de unidades en BC
    if not exists (
        select 1
          from av30_proceso.proceso s
          join av30_catastro_ext.unidades_bc u
                on u.id_catastro = s.id_catastro 
         where s.id = p_id_proceso
    ) then
        signal sqlstate '45001' 
           set message_text = 'no se ha calculado numero de unidades en BC para el catastro indicado';
    end if;

    insert into av30_simulacion.linea_construccion_ml(
           id_proceso,
           rol,
           num_linea,
           -- variables ML
           calidad,
           calidad_dummy,
           dest_bodega_habitacional,
           dest_comercio,
           dest_equipamiento,
           dest_estacionamiento,
           dest_habitacional,
           dest_oficina,
           dest_productivo,
           dest_otros,
           zona_norte,
           zona_centro,
           zona_sur,
           zona_austral,
           cons_0_1979,
           cons_1980_1999,
           cons_2000_2009,
           cons_2010_,
           num_pisos,
           unidades_en_bc,
           mtrl_acero,
           mtrl_adobe,
           mtrl_albanileria,
           mtrl_hormigon,
           mtrl_madera,
           mtrl_prefabricado
           -- mtrl_otros
    )
    select s.id,
           p.rol,
           l.num_linea,
           -- variables ML
           case when l.calidad > 0 then 6 - l.calidad else 0 end,
           case when l.calidad = 0 then 1 else 0 end,
           case when d.cod_destino_ml = 'B'                then 1 else 0 end, -- bodega habitacional
           case when d.cod_destino_ml = 'C'                then 1 else 0 end, -- comercio
           case when d.cod_destino_ml = 'E'                then 1 else 0 end, -- equipamiento
           case when d.cod_destino_ml = 'Z'                then 1 else 0 end, -- estacionamiento
           case when d.cod_destino_ml = 'H'                then 1 else 0 end, -- habitacional
           case when d.cod_destino_ml = 'O'                then 1 else 0 end, -- oficina
           case when d.cod_destino_ml = 'P'                then 1 else 0 end, -- productivo
           case when coalesce(d.cod_destino_ml, '*') = '*' then 1 else 0 end, -- otros
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'N' then 1 else 0 end, -- norte
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'C' then 1 else 0 end, -- centro, no RM
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'S' then 1 else 0 end, -- sur
           case when coalesce(z.cod_zona_ml, z_dr.cod_zona_ml) = 'A' then 1 else 0 end, -- austral
           case when l.ano_construccion between    1 and 1980 then 1 else 0 end, --    1 - 1979
           case when l.ano_construccion between 1981 and 2000 then 1 else 0 end, -- 1980 - 1999
           case when l.ano_construccion between 2001 and 2010 then 1 else 0 end, -- 2000 - 2009
           case when l.ano_construccion > 2010                then 1 else 0 end, -- 2010 - ...
           coalesce(p._piso_maximo_calculado, 1),    -- version correcta
           -- 1,                           -- version con piso maximo = 1
           -- l.numero_piso,               -- version compatibilidad ALGES
           coalesce(ubc.num_unidades, 1),  -- version correcta
           -- 1,                           -- version con densidad = 1
           case when cc.cod_clase_ml = 'AC' then 1 else 0 end, -- acero
           case when cc.cod_clase_ml = 'AD' then 1 else 0 end, -- adobe
           case when cc.cod_clase_ml = 'AL' then 1 else 0 end, -- albanileria
           case when cc.cod_clase_ml = 'HO' then 1 else 0 end, -- hormigon
           case when cc.cod_clase_ml = 'MA' then 1 else 0 end, -- madera
           case when cc.cod_clase_ml = 'PR' then 1 else 0 end  -- prefabricado
           -- case when cc.cod_clase_ml = '*'  then 1 else 0 end -- otros
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
      join av30_simulacion.predio ps 
            on ps.id_proceso = s.id_avaluo 
           and ps.rol = p.rol
      left join av30_catastro_ext.unidades_bc ubc
            on ubc.id_catastro = s.id_catastro 
           and ubc.rol = p.rol
      join av30_general.comuna cm
            on cm.codigo = p.cod_comuna
      left join av30_param_construccion.zona_ml z 
            on z.cod_direccion_regional = cm.cod_direccion_regional 
           and z.cod_comuna = p.cod_comuna 
      left join av30_param_construccion.zona_ml z_dr 
            on z_dr.cod_direccion_regional = cm.cod_direccion_regional 
           and z_dr.cod_comuna = '*'
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_construccion = 1
           -- and l.ano_construccion > 0 -- TODO: confirmar
           -- and l.numero_piso > 0      -- TODO: confirmar
      left join av30_param_construccion.clase_construccion_ml cc
            on cc.cod_clase = l.cod_clase
      left join av30_param_construccion.destino_ml d 
            on d.cod_destino = case when p.cod_destino = 'L' and l.superficie > 10
                                   then 'LL'
                                   else p.cod_destino
                               end
     where s.id = p_id_proceso; 

    insert into av30_simulacion.linea_construccion_calc_ml(
           id_proceso,
           rol,
           num_linea,
           clase,
           result_cls,
           result_avl
    )
    select s.id,
           l.rol,
           l.num_linea,
           ca.clase,
           -- eval funcion clasificacion
           ca.cls_calidad * l.calidad
           + ca.cls_calidad_dummy * l.calidad_dummy
           + ca.cls_dest_bodega_habitacional * l.dest_bodega_habitacional
           + ca.cls_dest_comercio * l.dest_comercio
           + ca.cls_dest_equipamiento * l.dest_equipamiento
           + ca.cls_dest_estacionamiento * l.dest_estacionamiento
           + ca.cls_dest_habitacional * l.dest_habitacional
           + ca.cls_dest_oficina * l.dest_oficina
           + ca.cls_dest_otros * l.dest_otros
           + ca.cls_dest_productivo * l.dest_productivo
           + ca.cls_zona_austral * l.zona_austral
           + ca.cls_zona_norte * l.zona_norte
           + ca.cls_zona_centro * l.zona_centro
           + ca.cls_zona_sur * l.zona_sur
           + ca.cls_cons_0_1979 * l.cons_0_1979
           + ca.cls_cons_1980_1999 * l.cons_1980_1999
           + ca.cls_cons_2000_2009 * l.cons_2000_2009
           + ca.cls_cons_2010_ * l.cons_2010_
           + ca.cls_num_pisos * l.num_pisos
           + ca.cls_unidades_en_bc * l.unidades_en_bc,
           -- eval funcion avaluo
           ca.avl_intercepto
           + ca.avl_calidad * l.calidad
           + ca.avl_mtrl_acero * l.mtrl_acero
           + ca.avl_mtrl_adobe * l.mtrl_adobe
           + ca.avl_mtrl_albanileria * l.mtrl_albanileria
           + ca.avl_mtrl_hormigon * l.mtrl_hormigon
           + ca.avl_mtrl_madera * l.mtrl_madera
           + ca.avl_mtrl_prefabricado * l.mtrl_prefabricado
           + ca.avl_unidades_en_bc * l.unidades_en_bc
           + ca.avl_num_pisos * l.num_pisos
      from av30_proceso.proceso s
      join av30_simulacion.linea_construccion_ml l
            on l.id_proceso = s.id_avaluo 
      join av30_param_construccion.coef_construccion_ml ca
            on ca.id_param = s.id_param_coef_construccion_ml
     where s.id = p_id_proceso 
       and l.calidad between 1 and 5
       and l.dest_bodega_habitacional
           + l.dest_comercio
           + l.dest_equipamiento
           + l.dest_estacionamiento
           + l.dest_habitacional
           + l.dest_oficina
           + l.dest_otros
           + l.dest_productivo
           = 1
       and l.cons_0_1979
           + l.cons_1980_1999
           + l.cons_2000_2009
           + l.cons_2010_
           = 1
       and l.mtrl_acero
           + l.mtrl_adobe
           + l.mtrl_albanileria
           + l.mtrl_hormigon
           + l.mtrl_madera
           + l.mtrl_prefabricado
           = 1
       -- and l.num_pisos > 0
           ;

    insert into av30_simulacion.linea_construccion_valor_unitario_ml(
           id_proceso,
           rol,
           num_linea,
           prb_clase1,
           prb_clase2,
           avl_clase1,
           avl_clase2,
           valor_unitario
    )
    select s.id,
           l1.rol,
           l1.num_linea,
           exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) 
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             as p1,
           exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls))
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             as p2,
           l1.result_avl,
           l2.result_avl,
           exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) 
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             * l1.result_avl
             +
             exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)) 
             / (exp(l1.result_cls - greatest(l1.result_cls, l2.result_cls)) + exp(l2.result_cls - greatest(l1.result_cls, l2.result_cls)))
             * l2.result_avl
             as valor_unitario
      from av30_proceso.proceso s
      join av30_simulacion.linea_construccion_calc_ml l1
            on l1.id_proceso = s.id_avaluo 
           and l1.clase = 1
      join av30_simulacion.linea_construccion_calc_ml l2
            on l2.id_proceso = s.id_avaluo 
           and l2.rol = l1.rol
           and l2.num_linea = l1.num_linea
           and l2.clase = 2
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo_ml(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,
           valor_unitario,
           avaluo)
    select s.id,
           l.rol,
           l.tipo,
           l.num_linea,
           l.superficie,
           round(v.valor_unitario * uf.valor * coalesce(pp.factor_construccion, 1)),
           round(round(v.valor_unitario * uf.valor * coalesce(pp.factor_construccion, 1))
               * l.superficie 
               -- * coalesce(c.factor_comuna, 1) -- TODO: reponer, se elimina por config!
               * coalesce(c.factor_condicion, 1)
               * coalesce(c.factor_depreciacion, 1)
               * coalesce(c.factor_otros, 1)
           )
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_general.uf uf 
            on uf.semestre = pp.moneda_simulacion
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_construccion = 1
      join av30_simulacion.linea_construccion_valor_unitario_ml v
            on v.id_proceso = s.id_avaluo
           and v.rol = p.rol
           and v.num_linea = l.num_linea
      join av30_simulacion.linea_construccion c
            on c.id_proceso = s.id_avaluo
           and c.rol = p.rol
           and c.num_linea = l.num_linea
     where s.id = p_id_proceso;
end;
//

delimiter ;
