use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_construccion_ml;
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

        call calcula_avaluo_construccion_ml(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create procedure calcula_avaluo_construccion_ml(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion_ml') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion_ml');

    insert into av30_simulacion.linea_construccion_ml(
           id_proceso,
           rol,
           num_linea,
           -- variables ML
           calidad,
           calidad_dummy,
           dest_comercio,
           dest_equipamiento,
           dest_habitacional,
           dest_oficina,
           dest_productivo,
           dest_otros,
           zona_norte,
           zona_no_rm, -- TODO: renombrar 'zona_centro'
           zona_sur,
           zona_austral,
           cons_0_1979,
           cons_1980_1999,
           cons_2000_2009,
           cons_2010_,
           num_pisos,
           mtrl_acero,
           mtrl_adobe,
           mtrl_albanileria,
           mtrl_hormigon,
           mtrl_madera,
           mtrl_prefabricado,
           mtrl_otros,
           unidades_en_bc
    select s.id
           p.rol,
           l.num_linea,
           -- variables ML
           case when l.calidad > 0 then 6 - l.calidad else 0 end,
           case when l.calidad = 0 then 1 else 0 end,
           case when d.cod_destino_ml = 'C'                then 1 else 0 end, -- comercio
           case when d.cod_destino_ml = 'E'                then 1 else 0 end, -- equipamiento
           case when d.cod_destino_ml = 'H'                then 1 else 0 end, -- habitacional
           case when d.cod_destino_ml = 'O'                then 1 else 0 end, -- oficina
           case when d.cod_destino_ml = 'P'                then 1 else 0 end, -- productivo
           case when coalesce(d.cod_destino_ml, '*') = '*' then 1 else 0 end, -- otros
           case when z.cod_zona_ml = 'N' then 1 else 0 end,    -- norte
           case when z.cod_zona_ml = 'C' then 1 else 0 end,    -- centro, no RM
           case when z.cod_zona_ml = 'S' then 1 else 0 end,    -- sur
           case when z.cod_zona_ml = 'A' then 1 else 0 end,    -- austral
           case when coalesce(l.ano_construccion, 0) < 1980   then 1 else 0 end, --    0 - 1979
           case when l.ano_construccion between 1980 and 1999 then 1 else 0 end, -- 1980 - 1999
           case when l.ano_construccion between 2000 and 2009 then 1 else 0 end, -- 2000 - 2009
           case when l.ano_construccion >= 2010               then 1 else 0 end, -- 2010 - ...
           pm.piso_maximo, -- TODO: confirmar
           case when cc.cod_clase_ml = 'AC' then 1 else 0 end, -- acero
           case when cc.cod_clase_ml = 'AD' then 1 else 0 end, -- adobe
           case when cc.cod_clase_ml = 'AL' then 1 else 0 end, -- albanileria
           case when cc.cod_clase_ml = 'HO' then 1 else 0 end, -- hormigon
           case when cc.cod_clase_ml = 'MA' then 1 else 0 end, -- madera
           case when cc.cod_clase_ml = 'PR' then 1 else 0 end, -- prefabricado
           case when cc.cod_clase_ml = '*'  then 1 else 0 end, -- otros
           pe.unidades_en_bc
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      join av30_catastro_ext.predio pe
            on pe.id_catastro = s.id_catastro 
           and pe.rol = p.rol
      left join av30_catastro_ext.piso_maximo pm
            on pm.id_catastro = s.id_catastro
           and pm.rol = p.rol 
      join av30_general.comuna cm
            on cm.codigo = p.cod_comuna
      join av30_param_construccion.zona_ml z 
            on z.cod_direccion_regional = cm.cod_direccion_regional 
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_construccion = 1
      join av30_param_construccion.clase_construccion_ml cc
            on cc.cod_clase = l.cod_clase
      left join av30_param_construccion.destino_ml d 
            on d.codigo = case when coalesce(l.cod_destino, p.cod_destino) = 'L' and l.superficie > 10
                              then 'LL'
                              else coalesce(l.cod_destino, p.cod_destino)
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
           + ca.cls_destino_comercio * l.destino_comercio
           + ca.cls_destino_equipamiento * l.destino_equipamiento
           + ca.cls_destino_habitacional * l.destino_habitacional
           + ca.cls_destino_oficina * l.destino_oficina
           + ca.cls_destino_otros * l.destino_otros
           + ca.cls_destino_productivo * l.destino_productivo
           + ca.cls_macrozona_austral * l.macrozona_austral
           + ca.cls_macrozona_norte * l.macrozona_norte
           + ca.cls_macrozona_no_rm * l.macrozona_no_rm
           + ca.cls_macrozona_sur * l.macrozona_sur
           + ca.cls_ano_construccion_0_1979 * l.ano_construccion_0_1979
           + ca.cls_ano_construccion_1980_1999 * l.ano_construccion_1980_1999
           + ca.cls_ano_construccion_2000_2009 * l.ano_construccion_2000_2009
           + ca.cls_ano_construccion_2010_ * l.ano_construccion_2010_
           + ca.cls_num_pisos * l.num_pisos,
           -- eval funcion avaluo
           ca.avl_intercepto
           + ca.avl_acero * l.acero
           + ca.avl_adobe * l.adobe
           + ca.avl_albanileria * l.albanileria
           + ca.avl_hormigon * l.hormigon
           + ca.avl_madera * l.madera
           + ca.avl_otros * l.otros
           + ca.avl_prefabricado * l.prefabricado
           + ca.avl_unidades_en_bc * l.unidades_en_bc
           + ca.avl_num_pisos * l.num_pisos
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      join av30_simulacion.linea_construccion_ml l
            on l.id_proceso = s.id_avaluo 
           and l.rol = p.rol
      join av30_param_construccion.coef_avaluo ca
            on ca.id_param = s.id_param_coef_construccion
     where s.id = p_id_proceso; 

    insert into av30_simulacion.linea_construccion_valor_unitario_ml(
           id_proceso,
           rol,
           num_linea,
           valor_unitario
    )
    select s.id,
           p.rol,
           l.num_linea,
           sum(exp(l.result_cls) * l.result_avl) / sum(exp(l.result_cls))
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      join av30_simulacion.linea_construccion_calc_ml l
            on l.id_proceso = s.id_avaluo 
           and l.rol = p.rol
     where s.id = p_id_proceso
     group by 1, 2, 3; 

    insert into av30_simulacion.linea_avaluo(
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
           c.valor_unitario,
           -- TODO: falta manejo UF!
           round(c.valor_unitario * l.superficie)
      from av30_proceso.proceso s
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna 
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_construccion = 1
      join av30_simulacion.linea_construccion_valor_unitario_ml c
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
    declare l_inflacion decimal(10,6);
    declare l_deflacion decimal(10,6);

    select coalesce(infl.factor_actualizacion, 1),
           coalesce(defl.factor_actualizacion, 1)
      into l_inflacion,
           l_deflacion
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_proceso.eac e
            on e.eac = s.eac
      left join av30_proceso.eac eb
            on eb.eac = e.eac_base
           and pp.es_simulacion0 = 1
      left join av30_general.cambio_moneda infl -- inflacion
            on infl.moneda1 = vco.moneda_montos
           and infl.moneda2 = coalesce(eb.moneda, e.moneda)
      left join av30_general.cambio_moneda defl -- deflacion
            on defl.moneda1 = coalesce(eb.moneda, e.moneda)
           and defl.moneda2 = vco.moneda_montos
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_construccion(
           id_proceso,
           rol,
           num_linea,
           -- factores construccion
           factor_comuna,
           factor_condicion,
           factor_corrector_comercial,
           factor_depreciacion,
           factor_guia_comercial,
           factor_otros,
           factor_pisos,
           -- avaluo
           valor_unitario)
    select s.id,
           lin.rol,
           lin.num_linea,
           lin.factor_comuna,
           lin.factor_condicion,
           lin.factor_corrector_comercial,
           fde.factor as factor_depreciacion,
           lin.factor_guia_comercial,
           lic.factor_otros,
           fpi.factor as factor_pisos,
           round(
               vcc.valor -- TODO: reincorporar soporte de UF, si se justifica hacia adelante
             * coalesce(pp.factor_construccion, 1)
             * l_inflacion
             / l_deflacion)
           as valor_unitario
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_construccion = 1
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
           and pre.tipo <> 'RP'
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      -- TODO: parametrizar uso de valores! como en construccion...
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      -- modificacion temporal, para sim 25
      -- left join av30_factor_pisos.muestra m 
      --       on m.rol = lin.rol
      -- fin modificacion sim 25
      join av30_param_construccion.valor_construccion vcc
            on vcc.id_param = s.id_param_valor_construccion
           and vcc.cod_clase = lic.cod_clase
           -- version estandar
           and vcc.calidad = lic.calidad
           -- modificacion temporal, para sim 25
           -- and vcc.calidad = case when pre.tiene_bien_comun = 1 and pre.cod_destino in ('L', 'Z') then coalesce(m.calidad_bc, lic.calidad) else lic.calidad end
      left join av30_simulacion.linea_factor fde
            on fde.id_proceso = s.id
           and fde.rol = lin.rol
           and fde.tipo = lin.tipo
           and fde.num_linea = lin.num_linea
           and fde.cod_factor = 'DEPRE'
      left join av30_simulacion.linea_factor fpi
            on fpi.id_proceso = s.id
           and fpi.rol = lin.rol
           and fpi.tipo = lin.tipo
           and fpi.num_linea = lin.num_linea
           and fpi.cod_factor = 'PISOS'
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,
           valor_unitario,
           factor_actualizacion, -- ojo, el valor unitario ya incluye esta actualizacion
           avaluo)
    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lic.superficie,
           -- valor unitario
           lco.valor_unitario,
           -- IPC
           l_inflacion / l_deflacion,
           -- avaluo
           round(lco.valor_unitario
               * lic.superficie 
               * coalesce(lco.factor_comuna, 1)
               * coalesce(lco.factor_condicion, 1)
               * coalesce(lco.factor_corrector_comercial, 1)
               * coalesce(lco.factor_depreciacion, 1)
               * coalesce(lco.factor_guia_comercial, 1)
               * coalesce(lco.factor_otros, 1)
               * coalesce(lco.factor_pisos, 1)
           )
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_construccion = 1
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_simulacion.linea_construccion lco
            on lco.id_proceso = s.id
           and lco.rol = lin.rol
           and lco.num_linea = lin.num_linea
     where s.id = p_id_proceso;
end;
//

delimiter ;
