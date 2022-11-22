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
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reav_ins_predios') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios');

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
           
           th.avaluo1,
           coalesce(etc.tasa1, eth.tasa1, et.tasa1),
           coalesce(etc.tasa2, etc.tasa1, eth.tasa2, eth.tasa1, et.tasa2, et.tasa1),
           coalesce(tc.tasa1, th.tasa1, t.tasa1),
           coalesce(tc.tasa2, tc.tasa1, th.tasa2, th.tasa1, t.tasa2, t.tasa1),
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_terreno else 0 end,         -- avaluo terreno anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_construccion else 0 end,    -- avaluo construccion anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_total else 0 end,           -- avaluo total anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_exento else 0 end,          -- avaluo exento anterior
           case when p.ano_vigencia_desde < eac.ano then cnt.cnt_pre_avl_exe_ajus else 0 end, -- avaluo exento anterior ajustado (por que? como generar este dato,
                                                                                   --                                  para no depender del proceso de informatica?)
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
      join eac -- eac proceso
            on eac.eac = r.eac
      join avaluo20.eac eab -- eac base
            on eab.eac = p.eac_base
      join eac_base e 
            on e.id_proceso = r.id
           and e.eac_base = p.eac_base
           and e.eac = r.eac
           and e.procesar = 1
      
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

      left join brtmpnosne sne
            on sne.id_proceso = r.id
           and sne.rol = p.rol

      -- para cargar el avaluo exento anterior desde stg_contribucion,
      -- si es que existe (de lo contrario, hay que ver de donde leer el dato)
      left join avaluo20_stage.stg_contribucion cnt
            on cnt.rol = p.rol
           -- por ahora omitimos el avaluo exento de stg_contribucion
           and 1 = 2
            
      left join avaluo20.cambio_moneda cam -- cambio moneda desde eac base
            on cam.moneda1 = eab.moneda
           and cam.moneda2 = eac.moneda

     where r.id = p_id_proceso
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt
       and (r.procesa_solo_sne = 0 or p.rol = sne.rol)

    /*
    select p_id_proceso,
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
           
           coalesce(t.tasa, min(etd.tasa), min(et.tasa)), -- tasa menor anterior
           coalesce(t.tasa, max(etd.tasa), max(et.tasa)), -- tasa mayor anterior
           coalesce(t.tasa, min(ptd.tasa), min(pt.tasa)), -- tasa menor simulacion
           coalesce(t.tasa, max(ptd.tasa), max(pt.tasa)), -- tasa mayor simulacion

           case when p.ano_vigencia_desde < eac.ano then p.avaluo_terreno else 0 end,         -- avaluo terreno anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_construccion else 0 end,    -- avaluo construccion anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_total else 0 end,           -- avaluo total anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_exento else 0 end,          -- avaluo exento anterior
           case when p.ano_vigencia_desde < eac.ano then cnt.cnt_pre_avl_exe_ajus else 0 end, -- avaluo exento anterior ajustado (por que? como generar este dato,
                                                                                   --                                  para no depender del proceso de informatica?)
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
      join avaluo20.eac -- eac proceso
            on eac.eac = r.eac
      join avaluo20.eac eab -- eac base
            on eab.eac = p.eac_base
      join eac_base e 
            on e.id_proceso = r.id
           and e.eac_base = p.eac_base
           and e.eac = r.eac
           and e.procesar = 1
      -- join factor_avaluo_global fag
      --       on fag.id_proceso = p_id_proceso
      --      and fag.eac_origen = p.eac_base
      left join eac_tasa etd
            on etd.eac = p.eac_base
           and etd.cod_comuna is null
           and etd.cod_destino = p.cod_destino
           and etd.tasa > 0
      left join eac_tasa et
            on et.eac = p.eac_base
           and et.cod_comuna is null
           and et.cod_destino is null
           and et.tasa > 0      
      left join proceso_tasa t
            on t.id_proceso = p_id_proceso
           and t.es_final = 1
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino is null
           and t.desde_avaluo = 0
           and t.hasta_avaluo is null
           and t.tasa = 0
      left join proceso_tasa ptd
            on ptd.id_proceso = p_id_proceso
           and ptd.es_final = 1
           and ptd.cod_comuna is null
           and ptd.cod_destino = p.cod_destino
           and ptd.tasa > 0
      left join proceso_tasa pt
            on pt.id_proceso = p_id_proceso
           and pt.es_final = 1
           and pt.cod_comuna is null
           and pt.cod_destino is null
           and pt.tasa > 0
      left join brtmpnosne sne
            on sne.id_proceso = p_id_proceso
           and sne.rol = p.rol

      -- para cargar el avaluo exento anterior desde stg_contribucion,
      -- si es que existe (de lo contrario, hay que ver de donde leer el dato)
      left join avaluo20_stage.stg_contribucion cnt
            on cnt.rol = p.rol
           -- por ahora omitimos el avaluo exento de stg_contribucion
           and 1 = 2
            
      left join avaluo20.cambio_moneda cam -- cambio moneda desde eac base
            on cam.moneda1 = eab.moneda
           and cam.moneda2 = eac.moneda

     where r.id = p_id_proceso
       
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt
       and (r.procesa_solo_sne = 0 or p.rol = sne.rol)
     
     group by
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.num_partes,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_ah,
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
           t.tasa,
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_terreno else 0 end,         -- avaluo terreno anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_construccion else 0 end,    -- avaluo construccion anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_total else 0 end,           -- avaluo total anterior
           case when p.ano_vigencia_desde < eac.ano then p.avaluo_exento else 0 end,          -- avaluo exento anterior
           case when p.ano_vigencia_desde < eac.ano then cnt.cnt_pre_avl_exe_ajus else 0 end, -- avaluo exento anterior ajustado (por que? como generar este dato,
           coalesce(cam.factor_actualizacion, 1),
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_periodo,
           p.avaluo_global,
           e.factor_avaluo_global
     */
     ;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios');
end;
//

/*
create 
-- definer = jnavarro 
procedure reav_ins_predios(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    if tarea_cerrada(p_id_proceso, '0', 'reav_ins_predios') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'reav_ins_predios');

    open l_cur_comuna;
    read_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call reav_ins_predios_comuna(p_id_proceso, l_cod_comuna);

        insert into log(id_proceso, texto) values(p_id_proceso, concat('insert into avaluo20.predio realizado para comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'reav_ins_predios');
    commit;

    -- esto es de version 1.0:
	-- se actualiza cuota_comparacion y hay_sobretasa,
	-- para dejar preparado el calculo de contribuciones
	-- variando las tasas
    -- call prepara_calculo_contribuciones2(p_id_proceso);
end;
//
*/

delimiter ;
