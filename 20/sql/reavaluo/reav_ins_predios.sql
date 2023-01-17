-- reav_ins_predios: insert predios (simulacion reavaluo)

use avaluo20;

delimiter ;
drop procedure if exists reav_ins_predios;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_predios(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    declare l_exencion_habitacional decimal(20,0);

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reav_ins_predios') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios');

    -- insert predios omitiendo hijos (que se procesan en insert siguiente)
    
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 1');

    select avaluo1
      into l_exencion_habitacional
      from proceso_tasa_2 th
     where th.id_proceso = p_id_proceso
       and th.es_final = 1
       and th.cod_destino = 'H';

    insert into predio(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           -- rol_padre,
           num_partes,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_ah_anterior,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           superficie_partes,

           rol_bc_1,
           factor_prorrateo_bc_1,
           avaluo_bc_1,
           avaluo_bc_prorrateado_1,
           unidades_bc_1,
           rol_bc_2,
           factor_prorrateo_bc_2,
           avaluo_bc_2,
           avaluo_bc_prorrateado_2,
           unidades_bc_2,

           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           factor_exencion2,
           otro,
           exencion_habitacional,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior_hist,
           avaluo_exento_anterior_hist,
           avaluo_exento_anterior_ext,
           factor_actualizacion,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo,
           avaluo_global,
           factor_avaluo_global,
           cuota_comparacion,
           cuota_base,
           cuota_sin_benef_alza_gradual,

           -- otros
           hay_reavaluo,
           hay_sobretasa
           )
    select r.id,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           -- p.rol_padre,
           p.num_partes,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_ah, -- cod_ah_anterior
           p.cod_destino,
           coalesce(u.cod_ubicacion, p.cod_ubicacion),
           p.superficie,
           p.superficie_terreno,
           p.superficie_partes,

           p.rol_bc_1,
           p.factor_prorrateo_bc_1,
           p.avaluo_bc_1,
           p.avaluo_bc_prorrateado_1,
           p.unidades_bc_1,
           p.rol_bc_2,
           p.factor_prorrateo_bc_2,
           p.avaluo_bc_2,
           p.avaluo_bc_prorrateado_2,
           p.unidades_bc_2,

           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.cod_exencion1,
           p.ano_exencion1,
           p.factor_exencion1,
           p.cod_exencion2,
           p.ano_exencion2,
           p.factor_exencion2,
           p.otro,
           
           l_exencion_habitacional,
           coalesce(etc.tasa1, eth.tasa1, et.tasa1),
           coalesce(etc.tasa2, etc.tasa1, eth.tasa2, eth.tasa1, et.tasa2, et.tasa1),
           coalesce(tc.tasa1, th.tasa1, t.tasa1),
           coalesce(tc.tasa2, tc.tasa1, th.tasa2, th.tasa1, t.tasa2, t.tasa1),
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_terreno else 0 end,         -- avaluo terreno anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_construccion else 0 end,    -- avaluo construccion anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_total else 0 end,           -- avaluo total anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_exento else 0 end,          -- avaluo exento anterior
           -- case when p.ano_vigencia_desde < eac.ano then cnt.cnt_pre_avl_exe_ajus else 0 end, -- avaluo exento anterior ajustado (por que? como generar este dato,
                                                                                   --                                  para no depender del proceso de informatica?)
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_exento else 0 end,          -- avaluo exento anterior
           coalesce(cam.factor_actualizacion, 1),
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_periodo,
           p.avaluo_global,
           e.factor_avaluo_global,
           0, -- cuota_comparacion
           0, -- cuota_base
           0, -- cuota_sin_benef_alza_gradual

           -- otros
           0, -- hay reavaluo
           0  -- hay sobretasa
      from proceso r -- simulacion reavaluo
      join proceso c -- catastro
            on c.id = r.id_catastro
      join predio p
            on p.id_proceso = c.id
           and p.cod_comuna = p_cod_comuna
           and p.tipo <> 'PA'
      join eac -- eac proceso
            on eac.eac = r.eac
      join avaluo20.eac eab -- eac base
            on eab.eac = p.eac_base
      join eac_base e 
            on e.id_proceso = r.id
           and e.eac_base = p.eac_base
           and e.eac = r.eac
           and e.procesar = 1
      
      -- left join brtmpnosne sne
      join brtmpnosne sne
            on sne.id_proceso = r.id
           and sne.rol = p.rol

      left join eac_tasa_2 etc
            on etc.eac = p.eac_base
           and etc.cod_comuna = p.cod_comuna
      left join eac_tasa_2 eth
            on eth.eac = p.eac_base
           and eth.cod_destino = 'H'
           and eth.cod_destino = p.cod_destino
      left join avaluo20.eac_tasa_2 et
            on et.eac = p.eac_base
           and et.cod_comuna is null
           and et.cod_destino is null
           and p.cod_destino != 'H'

      left join avaluo20.proceso_tasa_2 tc
            on tc.id_proceso = r.id
           and tc.es_final = 1
           and tc.cod_comuna = p.cod_comuna
      left join avaluo20.proceso_tasa_2 th
            on th.id_proceso = r.id
           and th.es_final = 1
           and th.cod_destino = 'H'
           and th.cod_destino = p.cod_destino
      left join avaluo20.proceso_tasa_2 t
            on t.id_proceso = r.id
           and t.es_final = 1
           and t.cod_comuna is null
           and t.cod_destino is null
           and p.cod_destino != 'H'

/*
      -- para cargar el avaluo exento anterior desde stg_contribucion,
      -- si es que existe (de lo contrario, hay que ver de donde leer el dato)
      left join avaluo20_stage.stg_contribucion cnt
            on cnt.rol = p.rol
           -- por ahora omitimos el avaluo exento de stg_contribucion
           and 1 = 2
*/
      left join avaluo20.cambio_moneda cam -- cambio moneda desde eac base
            on cam.moneda1 = eab.moneda
           and cam.moneda2 = eac.moneda

      left join ubicacion u
            on u.id_proceso = r.id
           and u.rol = p.rol_actual
            
     where r.id = p_id_proceso
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt
  
       -- and (r.procesa_solo_sne = 0 or p.rol = sne.rol)
       ;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 1');

    -- insert predios hijos
    
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 2');

    insert into predio(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           rol_padre,
           num_partes,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_ah_anterior,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           superficie_partes,

           rol_bc_1,
           factor_prorrateo_bc_1,
           avaluo_bc_1,
           avaluo_bc_prorrateado_1,
           unidades_bc_1,
           rol_bc_2,
           factor_prorrateo_bc_2,
           avaluo_bc_2,
           avaluo_bc_prorrateado_2,
           unidades_bc_2,

           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           factor_exencion2,
           otro,
           exencion_habitacional,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior_hist,
           avaluo_exento_anterior_hist,
           avaluo_exento_anterior_ext,
           factor_actualizacion,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo,
           avaluo_global,
           factor_avaluo_global,
           cuota_comparacion,
           cuota_base,
           cuota_sin_benef_alza_gradual,

           -- otros
           hay_reavaluo,
           hay_sobretasa
           )
    select r.id,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.num_partes,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_ah, -- cod_ah_anterior
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.superficie_terreno,
           p.superficie_partes,

           p.rol_bc_1,
           p.factor_prorrateo_bc_1,
           p.avaluo_bc_1,
           p.avaluo_bc_prorrateado_1,
           p.unidades_bc_1,
           p.rol_bc_2,
           p.factor_prorrateo_bc_2,
           p.avaluo_bc_2,
           p.avaluo_bc_prorrateado_2,
           p.unidades_bc_2,

           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.cod_exencion1,
           p.ano_exencion1,
           p.factor_exencion1,
           p.cod_exencion2,
           p.ano_exencion2,
           p.factor_exencion2,
           p.otro,
           
           l_exencion_habitacional,
           coalesce(etc.tasa1, eth.tasa1, et.tasa1),
           coalesce(etc.tasa2, etc.tasa1, eth.tasa2, eth.tasa1, et.tasa2, et.tasa1),
           coalesce(tc.tasa1, th.tasa1, t.tasa1),
           coalesce(tc.tasa2, tc.tasa1, th.tasa2, th.tasa1, t.tasa2, t.tasa1),
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_terreno else 0 end,         -- avaluo terreno anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_construccion else 0 end,    -- avaluo construccion anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_total else 0 end,           -- avaluo total anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_exento else 0 end,          -- avaluo exento anterior
           -- case when p.ano_vigencia_desde < eac.ano then cnt.cnt_pre_avl_exe_ajus else 0 end, -- avaluo exento anterior ajustado (por que? como generar este dato,
                                                                                   --                                  para no depender del proceso de informatica?)
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_exento else 0 end,          -- avaluo exento anterior
           coalesce(cam.factor_actualizacion, 1),
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_periodo,
           p.avaluo_global,
           e.factor_avaluo_global,
           0, -- cuota_comparacion
           0, -- cuota_base
           0, -- cuota_sin_benef_alza_gradual

           -- otros
           0, -- hay reavaluo
           0  -- hay sobretasa
      from proceso r -- simulacion reavaluo
      join proceso c -- catastro
            on c.id = r.id_catastro
      join predio p
            on p.id_proceso = c.id
           and p.cod_comuna = p_cod_comuna
           and p.tipo = 'PA'
      join eac -- eac proceso
            on eac.eac = r.eac
      join avaluo20.eac eab -- eac base
            on eab.eac = p.eac_base
      join eac_base e 
            on e.id_proceso = r.id
           and e.eac_base = p.eac_base
           and e.eac = r.eac
           and e.procesar = 1
      
      -- left join brtmpnosne sne
      join brtmpnosne sne
            on sne.id_proceso = r.id
           and sne.rol = p.rol_padre

      left join eac_tasa_2 etc
            on etc.eac = p.eac_base
           and etc.cod_comuna = p.cod_comuna
      left join eac_tasa_2 eth
            on eth.eac = p.eac_base
           and eth.cod_destino = 'H'
           and eth.cod_destino = p.cod_destino
      left join avaluo20.eac_tasa_2 et
            on et.eac = p.eac_base
           and et.cod_comuna is null
           and et.cod_destino is null
           and p.cod_destino != 'H'

      left join avaluo20.proceso_tasa_2 tc
            on tc.id_proceso = r.id
           and tc.es_final = 1
           and tc.cod_comuna = p.cod_comuna
      left join avaluo20.proceso_tasa_2 th
            on th.id_proceso = r.id
           and th.es_final = 1
           and th.cod_destino = 'H'
           and th.cod_destino = p.cod_destino
      left join avaluo20.proceso_tasa_2 t
            on t.id_proceso = r.id
           and t.es_final = 1
           and t.cod_comuna is null
           and t.cod_destino is null
           and p.cod_destino != 'H'

/*
      -- para cargar el avaluo exento anterior desde stg_contribucion,
      -- si es que existe (de lo contrario, hay que ver de donde leer el dato)
      left join avaluo20_stage.stg_contribucion cnt
            on cnt.rol = p.rol
           -- por ahora omitimos el avaluo exento de stg_contribucion
           and 1 = 2
*/
      left join avaluo20.cambio_moneda cam -- cambio moneda desde eac base
            on cam.moneda1 = eab.moneda
           and cam.moneda2 = eac.moneda

     where r.id = p_id_proceso
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt
  
       -- and (r.procesa_solo_sne = 0 or p.rol = sne.rol)
       ;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 2');

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios');
end;
//

delimiter ;
