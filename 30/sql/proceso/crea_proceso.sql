delimiter ;

drop procedure if exists avaluo30.crea_proceso;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.crea_proceso(
    p_id_param_proceso int,
    out p_id_proceso_creado int
) modifies sql data
begin
    declare l_count_procesos int;
    declare l_id_catastro int;
    declare l_simulacion int;

    select max(c.id)
      into l_id_catastro
      from av30_catastro.catastro c
      join av30_proceso.param_proceso pp 
            on pp.id = p_id_param_proceso
           and pp.eac = c.eac
     where c.tipo = 'catastro'
       and c.activo = 1;

    if l_id_catastro is null then
        signal sqlstate '45000' 
           set message_text = 'no se encuentra catastro';
    end if;

    select max(s.simulacion)
      into l_simulacion
      from av30_proceso.param_proceso pp 
      join av30_proceso.proceso s
            on s.tipo = 'simulacion'
           and s.eac = pp.eac
     where pp.id = p_id_param_proceso
       -- and s.simulacion < 100; -- las simulaciones >= 100 son un espacio para otras simulaciones
       ;

    select count(*)
      into l_count_procesos
      from av30_proceso.param_proceso pp 
      left join av30_proceso.param_compuesto fag
            on fag.nombre = 'factor_avaluo_global' 
           and fag.eac = pp.eac 
           and fag.activo = 1
      -- param suelo
      left join av30_proceso.param_compuesto fdc
            on fdc.nombre = 'factor_distancia_camino' 
           and fdc.eac = pp.eac 
           and fdc.activo = 1
      left join av30_proceso.param_compuesto vsu
            on vsu.nombre = 'valor_suelo' 
           and vsu.eac = pp.eac 
           and vsu.activo = 1
      -- param terreno
      left join av30_proceso.param_compuesto aho
            on aho.nombre = 'area_homogenea' 
           and aho.eac = pp.eac 
           and aho.activo = 1
      left join av30_proceso.param_compuesto dtp
            on dtp.nombre = 'datos_terreno_predio' 
           and dtp.eac = pp.eac 
           and dtp.activo = 1
      left join av30_proceso.param_compuesto dtl
            on dtl.nombre = 'datos_terreno_linea' 
           and dtl.eac = pp.eac 
           and dtl.activo = 1
      left join av30_proceso.param_compuesto fal
            on fal.nombre = 'factor_altura' 
           and fal.eac = pp.eac 
           and fal.activo = 1
      left join av30_proceso.param_compuesto fff
            on fff.nombre = 'factor_frente_fondo' 
           and fff.eac = pp.eac 
           and fff.activo = 1
      left join av30_proceso.param_compuesto fsu
            on fsu.nombre = 'factor_superficie' 
           and fsu.eac = pp.eac 
           and fsu.activo = 1
      left join av30_proceso.param_compuesto frn
            on frn.nombre = 'frente' 
           and frn.eac = pp.eac 
           and frn.activo = 1
      left join av30_proceso.param_compuesto vte
            on vte.nombre = 'valor_terreno' 
           and vte.eac = pp.eac 
           and vte.activo = 1
      -- param construccion
      left join av30_proceso.param_compuesto fco
            on fco.nombre = 'factor_comercial' 
           and fco.eac = pp.eac 
           and fco.activo = 1
      left join av30_proceso.param_compuesto fcc
            on fcc.nombre = 'factor_construccion' 
           and fcc.eac = pp.eac 
           and fcc.activo = 1
      left join av30_proceso.param_compuesto fdp
            on fdp.nombre = 'factor_depreciacion' 
           and fdp.eac = pp.eac 
           and fdp.activo = 1
      left join av30_proceso.param_compuesto fpi
            on fpi.nombre = 'factor_construccion_altura' 
           and fpi.eac = pp.eac 
           and fpi.activo = 1
      left join av30_proceso.param_compuesto sca
            on sca.nombre = 'sin_coef_altura' 
           and sca.eac = pp.eac 
           and sca.activo = 1
      join av30_proceso.param_compuesto vco
            on vco.nombre = 'valor_construccion' 
           and vco.eac = pp.eac 
           and vco.activo = 1
      -- param predios
      left join av30_proceso.param_compuesto dam
            on dam.nombre = 'damnificado' 
           and dam.eac = pp.eac 
           and dam.activo = 1
      left join av30_proceso.param_compuesto dfl
            on dfl.nombre = 'dfl2' 
           and dfl.eac = pp.eac 
           and dfl.activo = 1
      left join av30_proceso.param_compuesto exn
            on exn.nombre = 'exencion' 
           and exn.eac = pp.eac 
           and exn.activo = 1
      left join av30_proceso.param_compuesto sne
            on sne.nombre = 'sne' 
           and sne.eac = pp.eac 
           and sne.activo = 1
      left join av30_proceso.param_compuesto tsc
            on tsc.nombre = 'tipo_sne_carta' 
           and tsc.eac = pp.eac 
           and tsc.activo = 1
      left join av30_proceso.param_compuesto ubi
            on ubi.nombre = 'ubicacion' 
           and ubi.eac = pp.eac 
           and ubi.activo = 1
      -- param giro
      left join av30_proceso.param_compuesto cex
            on cex.nombre = 'comuna_exenta' 
           and cex.eac = pp.eac 
           and cex.activo = 1
      left join av30_proceso.param_compuesto bam
            on bam.nombre = 'bam' 
           and bam.eac = pp.eac 
           and bam.activo = 1
      left join av30_proceso.param_compuesto sst
            on sst.nombre = 'sin_sobretasa' 
           and sst.eac = pp.eac 
           and sst.activo = 1
      join av30_proceso.param_compuesto tas
            on tas.nombre = 'tasa' 
           and tas.eac = pp.eac 
           and tas.activo = 1
     where pp.id = p_id_param_proceso;

    if coalesce(l_count_procesos, 0) = 0 then 
        signal sqlstate '45000'
           set message_text = 'no hay parametros con el id_param_proceso indicado!';
    end if;

    if l_count_procesos > 1 then 
        signal sqlstate '45000'
           set message_text = 'hay mas de una combinacion de parametros para el id_param_proceso indicado!';
    end if;

    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_param_proceso,
           rol,
           cod_comuna,
           id_conjunto_predios,
           tasa,
           -- param proceso
           id_param_factor_avaluo_global,
           -- param suelo
           id_param_factor_distancia_camino,
           id_param_valor_suelo,
           -- param terreno
           -- id_param_area_homogenea,
           id_param_datos_terreno_predio,
           id_param_datos_terreno_linea,
           id_param_factor_altura,
           id_param_factor_frente_fondo,
           id_param_factor_superficie,
           id_param_frente,
           id_param_valor_terreno,
           -- param construccion
           id_param_factor_comercial,
           id_param_factor_construccion,
           id_param_factor_construccion_altura,
           id_param_factor_depreciacion,
           id_param_sin_coef_altura,
           id_param_valor_construccion,
           -- param predio
           id_param_damnificado,
           id_param_dfl2,
           id_param_exencion,
           id_param_sne,
           id_param_tipo_sne_carta,
           id_param_ubicacion,
           -- param giro
           id_param_comuna_exenta,
           id_param_tasa,
           id_param_bam,
           id_param_sin_sobretasa,
           -- otros
           id_catastro,
           id_avaluo,
           tipo,
           es_final,
           descripcion,
           fecha_proceso
           -- por ahora...
           -- moneda_construccion,
           -- moneda_terreno
    )
    select pp.eac,
           coalesce(l_simulacion, 0) + 1,
           pp.id,
           null, -- rol
           null, -- cod_comuna
           null, -- id_conjunto_predios
           0, -- tasa
           -- param proceso
           coalesce(fag.id_ref, fag.id),
           -- param suelo
           coalesce(fdc.id_ref, fdc.id),
           coalesce(vsu.id_ref, vsu.id),
           -- param terreno
           -- coalesce(aho.id_ref, aho.id),
           coalesce(dtp.id_ref, dtp.id),
           coalesce(dtl.id_ref, dtl.id),
           coalesce(fal.id_ref, fal.id),
           coalesce(fff.id_ref, fff.id),
           coalesce(fsu.id_ref, fsu.id),
           coalesce(frn.id_ref, frn.id),
           coalesce(vte.id_ref, vte.id),
           -- param construccion
           coalesce(fco.id_ref, fco.id), -- factor comercial
           coalesce(fcc.id_ref, fcc.id), -- factor construccion
           coalesce(fpi.id_ref, fpi.id), -- factor construccion altura
           coalesce(fdp.id_ref, fdp.id), -- factor depreciacion
           coalesce(sca.id_ref, sca.id), -- predios sin coef altura
           coalesce(vco.id_ref, vco.id), -- valores construccion
           -- param predio
           coalesce(dam.id_ref, dam.id),
           coalesce(dfl.id_ref, dfl.id),
           coalesce(exn.id_ref, exn.id),
           coalesce(sne.id_ref, sne.id),
           coalesce(tsc.id_ref, tsc.id),
           coalesce(ubi.id_ref, ubi.id),
           -- param giro
           coalesce(cex.id_ref, cex.id),
           coalesce(tas.id_ref, tas.id),
           coalesce(bam.id_ref, bam.id),
           coalesce(sst.id_ref, sst.id),
           -- otros
           l_id_catastro,
           -1, -- id_avaluo, se restablece luego con el id generado
           'simulacion',
           0,  -- es_final
           'simulacion creada por crea_proceso()',
           sysdate()
           -- por ahora
           -- pp.moneda_construccion,
           -- case when s.eac = '16' then 20241 else 20221 end -- cuando se estructuren los valores de terreno esto desaparecera
      from av30_proceso.param_proceso pp 
      left join av30_proceso.param_compuesto fag
            on fag.nombre = 'factor_avaluo_global' 
           and fag.eac = pp.eac 
           and fag.activo = 1
      -- param suelo
      left join av30_proceso.param_compuesto fdc
            on fdc.nombre = 'factor_distancia_camino' 
           and fdc.eac = pp.eac 
           and fdc.activo = 1
      left join av30_proceso.param_compuesto vsu
            on vsu.nombre = 'valor_suelo' 
           and vsu.eac = pp.eac 
           and vsu.activo = 1
      -- param terreno
      /*
      left join av30_proceso.param_compuesto aho
            on aho.nombre = 'area_homogenea' 
           and aho.eac = pp.eac 
           and aho.activo = 1
      */     
      left join av30_proceso.param_compuesto dtp
            on dtp.nombre = 'datos_terreno_predio' 
           and dtp.eac = pp.eac 
           and dtp.activo = 1
      left join av30_proceso.param_compuesto dtl
            on dtl.nombre = 'datos_terreno_linea' 
           and dtl.eac = pp.eac 
           and dtl.activo = 1
      left join av30_proceso.param_compuesto fal
            on fal.nombre = 'factor_altura' 
           and fal.eac = pp.eac 
           and fal.activo = 1
      left join av30_proceso.param_compuesto fff
            on fff.nombre = 'factor_frente_fondo' 
           and fff.eac = pp.eac 
           and fff.activo = 1
      left join av30_proceso.param_compuesto fsu
            on fsu.nombre = 'factor_superficie' 
           and fsu.eac = pp.eac 
           and fsu.activo = 1
      left join av30_proceso.param_compuesto frn
            on frn.nombre = 'frente' 
           and frn.eac = pp.eac 
           and frn.activo = 1
      left join av30_proceso.param_compuesto vte
            on vte.nombre = 'valor_terreno' 
           and vte.eac = pp.eac 
           and vte.activo = 1
      -- param construccion
      left join av30_proceso.param_compuesto fco
            on fco.nombre = 'factor_comercial' 
           and fco.eac = pp.eac 
           and fco.activo = 1
      left join av30_proceso.param_compuesto fcc
            on fcc.nombre = 'factor_construccion' 
           and fcc.eac = pp.eac 
           and fcc.activo = 1
      left join av30_proceso.param_compuesto fpi
            on fpi.nombre = 'factor_construccion_altura' 
           and fpi.eac = pp.eac 
           and fpi.activo = 1
      left join av30_proceso.param_compuesto fdp
            on fdp.nombre = 'factor_depreciacion' 
           and fdp.eac = pp.eac 
           and fdp.activo = 1
      left join av30_proceso.param_compuesto sca
            on sca.nombre = 'sin_coef_altura' 
           and sca.eac = pp.eac 
           and sca.activo = 1
      join av30_proceso.param_compuesto vco
            on vco.nombre = 'valor_construccion' 
           and vco.eac = pp.eac 
           and vco.activo = 1
      -- param predios
      left join av30_proceso.param_compuesto dam
            on dam.nombre = 'damnificado' 
           and dam.eac = pp.eac 
           and dam.activo = 1
      left join av30_proceso.param_compuesto dfl
            on dfl.nombre = 'dfl2' 
           and dfl.eac = pp.eac 
           and dfl.activo = 1
      left join av30_proceso.param_compuesto exn
            on exn.nombre = 'exencion' 
           and exn.eac = pp.eac 
           and exn.activo = 1
      left join av30_proceso.param_compuesto sne
            on sne.nombre = 'sne' 
           and sne.eac = pp.eac 
           and sne.activo = 1
      left join av30_proceso.param_compuesto tsc
            on tsc.nombre = 'tipo_sne_carta' 
           and tsc.eac = pp.eac 
           and tsc.activo = 1
      left join av30_proceso.param_compuesto ubi
            on ubi.nombre = 'ubicacion' 
           and ubi.eac = pp.eac 
           and ubi.activo = 1
      -- param giro
      left join av30_proceso.param_compuesto cex
            on cex.nombre = 'comuna_exenta' 
           and cex.eac = pp.eac 
           and cex.activo = 1
      left join av30_proceso.param_compuesto bam
            on bam.nombre = 'bam' 
           and bam.eac = pp.eac 
           and bam.activo = 1
      left join av30_proceso.param_compuesto sst
            on sst.nombre = 'sin_sobretasa' 
           and sst.eac = pp.eac 
           and sst.activo = 1
      join av30_proceso.param_compuesto tas
            on tas.nombre = 'tasa' 
           and tas.eac = pp.eac 
           and tas.activo = 1
     where pp.id = p_id_param_proceso;

    set p_id_proceso_creado := last_insert_id();

    -- id_avaluo <- id_proceso (al calcular solo giro, esto puede modificarse, posteriormente)
    update av30_proceso.proceso
       set id_avaluo = id
     where id = p_id_proceso_creado
       and id_avaluo = -1;

    -- set simulacion=0 si corresponde
    update av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
           and pp.es_simulacion0 = 1
      left join av30_proceso.proceso s0 
            on s0.tipo = 'simulacion'
           and s0.eac = s.eac
           and s0.simulacion = 0
       set s.simulacion = 0
     where s.id = p_id_proceso_creado
       and s0.id is null;
end;
//

delimiter ;
