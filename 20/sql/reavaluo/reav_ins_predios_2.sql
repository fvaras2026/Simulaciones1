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
      from v_ultima_simulacion r -- simulacion reavaluo
      join proceso c -- catastro
            on c.id = r.id_catastro
      join predio p
            on p.id_proceso = c.id
           and p.cod_comuna = '16401'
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
            on t.id_proceso = r.id
           and t.es_final = 1
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino is null
           and t.desde_avaluo = 0
           and t.hasta_avaluo is null
           and t.tasa = 0
      left join proceso_tasa ptd
            on ptd.id_proceso = r.id
           and ptd.es_final = 1
           and ptd.cod_comuna is null
           and ptd.cod_destino = p.cod_destino
           and ptd.tasa > 0
      left join proceso_tasa pt
            on pt.id_proceso = r.id
           and pt.es_final = 1
           and pt.cod_comuna is null
           and pt.cod_destino is null
           and pt.tasa > 0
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

     where 
       
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt
           (r.procesa_solo_sne = 0 or p.rol = sne.rol)
     
     group by
           r.id,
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

  into outfile 'export/predios02.csv' 
fields terminated by '|' 
 lines terminated by '\n';
