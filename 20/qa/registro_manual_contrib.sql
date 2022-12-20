use avaluo20;

-- respaldo 
create table qa.predio388_av_ex_ant as
select rol, avaluo_exento_anterior_ext
  from predio
 where id_proceso = 388
   and avaluo_exento_anterior_ext is not null;

-- se corrige avaluo_total_anterior_ext, avaluo_exento_anterior_ext
update predio p
  join predio p0
        on p0.id_proceso = 356
       and p0.rol = p.rol
   set p.avaluo_total_anterior_ext = p0.avaluo_total,
       p.avaluo_exento_anterior_ext = p0.avaluo_exento
 where p.id_proceso = 388;

-- revision diferencias avaluo_anterior, avaluo_exento_anterior
select count(*)
  from predio p
  join predio p0
        on p0.id_proceso = 415
       and p0.rol = p.rol
 where p.id_proceso = 425
   -- and coalesce(p.avaluo_total_anterior, 0) <> coalesce(p0.avaluo_total, 0)
   and coalesce(p.avaluo_exento_anterior, 0) <> coalesce(p0.avaluo_exento, 0)
   ;

select p.rol,
       p0.avaluo_total,
       p.avaluo_total_anterior,
       p.avaluo_total_anterior_ext
  from predio p
  join predio p0
        on p0.id_proceso = 415
       and p0.rol = p.rol
 where p.id_proceso = 425
   and coalesce(p.avaluo_total_anterior, 0) <> coalesce(p0.avaluo_total, 0)
   -- and p.avaluo_exento_anterior <> p0.avaluo_exento
   ;

-- insert contribuciones catastro
    insert into avaluo20.contribucion(
           id_proceso,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           cod_destino,
           piso_avaluo_tasa1_mbase,
           tasa1,
           piso_avaluo_tasa2_mbase,
           tasa2,
           avaluo_total_anterior_mbase,
           avaluo_exento_anterior_mbase,
           avaluo_afecto_anterior_mbase,
           avaluo_total_mbase,
           avaluo_exento_mbase,
           avaluo_afecto_mbase,
           cuota_neta_anterior_mbase,
           cuota_sobretasa_anterior_mbase,
           cuota_adicional_anterior_mbase,
           cuota_comparacion_anterior_mbase,
           cuota_base_anterior_mbase,
           cuota_base_anterior_ind,
           cuota_anterior_mbase,
           concepto_giro_anterior,
           -- cuota_sin_alza_gradual_ext, -- por ahora no se esta cargando en stage
           cuota_sobretasa_ext,
           cuota_adicional_ext,
           cuota_neta_bam_mbase,
           cuota_neta1_ext,
           cuota_neta2_ext,
           cuota1_concepto_ext,
           cuota2_concepto_ext,
           cuota1_ext,
           cuota2_ext,
           afecto,
           exento)
    select p.id_proceso,
           c.cnt_eac_origen,
           coalesce(rcc.rol_cnp, c.rol_actual),
           c.comuna_actual,
           c.manzana_actual,
           c.predio_actual,
           p.cod_destino,
           case when tc.eac is not null then tc.avaluo1
                when td.eac is not null then td.avaluo1
                else                         t.avaluo1
           end,
           case when tc.eac is not null then tc.tasa1
                when td.eac is not null then td.tasa1
                else                         t.tasa1
           end,
           case when tc.eac is not null then tc.avaluo2
                when td.eac is not null then td.avaluo2
                else                         t.avaluo2
           end,
           case when tc.eac is not null then tc.tasa2
                when td.eac is not null then td.tasa2
                else                         t.tasa2
           end,
           c.cnt_pre_avl_total,
           c.cnt_pre_avl_exento,
           c.cnt_pre_avl_afecto,
           p.avaluo_total_ext,   -- c.cnt_pre_avl_total esta en moneda actual!
           p.avaluo_exento_ext,  -- c.cnt_pre_avl_exento esta en moneda actual!
           c.cnt_reav_avl_afecto,
           c.cnt_pre_neta,
           c.cnt_pre_sobretasa,
           c.cnt_pre_adic,
           c.cnt_pre_cuota_compara,
           c.cnt_pre_cbase,
           c.cnt_ind_cbase,
           c.cnt_pre_tot_pago,
           c.cnt_pre_concepto,
           -- c.cnt_reav1_tot_sinb,
           c.cnt_reav1_sobretasa,
           c.cnt_reav1_adic,
           c.cnt_contrib_bam,
           c.cnt_reav1_neta,
           c.cnt_reav2_neta,
           coalesce(c.cnt_reav1_concepto, c.concepto),
           c.cnt_reav2_concepto,
           c.cnt_reav1_tot_pago,
           c.cnt_reav2_tot_pago,
           c.afecto,
           c.exento
      from avaluo20_stage.stg_contribucion c
      join avaluo20.predio p
            on p.id_proceso = 415
           and p.rol_actual = c.rol_actual
      -- para reducir el ambito a lo necesario
      join avaluo20.predio pp
            on pp.id_proceso = 425
           and pp.rol = p.rol
      left join avaluo20_stage.stg_contribucion c0
            on c0.rol_actual = c.rol_actual
           and c0.cnt_eac_origen > c.cnt_eac_origen
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.rol_actual = c.rol_actual
      left join avaluo20.eac_tasa_2 tc
            on tc.eac = c.cnt_eac_origen
           and tc.cod_comuna = c.comuna_actual
           and tc.cod_destino is null
      left join avaluo20.eac_tasa_2 td
            on td.eac = c.cnt_eac_origen
           and td.cod_comuna is null
           and td.cod_destino = p.cod_destino
      left join avaluo20.eac_tasa_2 t
            on t.eac = c.cnt_eac_origen
           and t.cod_comuna is null
           and t.cod_destino is null
     where c0.rol is null;

-- insert contribuciones simulacion
    insert into contribucion(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           cod_destino,

           piso_avaluo_tasa1_mbase,
           tasa1,
           piso_avaluo_tasa2_mbase,
           tasa2,

           actualizacion_anterior_destino,
           actualizacion_destino_contrib,

           avaluo_total_anterior_mbase,
           avaluo_exento_anterior_mbase,
           cuota_sin_alza_gradual_anterior_mbase,
           cuota_base_minima_mbase,
           avaluo_total_mbase,
           avaluo_exento_mbase,
           tiene_sobretasa,
           cuota_neta_bam_mbase,
           cuota_adicional_bam_mbase,
           cuota_sobretasa_bam_mbase
           )
    select p.id_proceso,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.cod_destino,

           case when tc.id_proceso is not null then tc.avaluo1
                when td.id_proceso is not null then td.avaluo1
                else                                t.avaluo1
           end,
           case when tc.id_proceso is not null then tc.tasa1
                when td.id_proceso is not null then td.tasa1
                else                                t.tasa1
           end,
           case when tc.id_proceso is not null then tc.avaluo2
                when td.id_proceso is not null then td.avaluo2
                else                                t.avaluo2
           end,
           case when tc.id_proceso is not null then tc.tasa2
                when td.id_proceso is not null then td.tasa2
                else                                t.tasa2
           end,

           coalesce(cab.factor_actualizacion, 1), -- actualizacion_anterior_destino
           coalesce(cam.factor_actualizacion, 1), -- actualizacion_destino_contrib

           p.avaluo_total_anterior,
           p.avaluo_exento_anterior,
           c.cuota_sin_alza_gradual,
           s.cuota_base_minima,
           p.avaluo_total,
           p.avaluo_exento,
           case when sne.id_proceso is not null
                 and n.id_proceso is null
                 and p.cod_ubicacion = 'U'
                 and not ((coalesce(p.anulacion_sobretasa, '_') like '%T%' or
                           coalesce(p.anulacion_sobretasa, '_') like '%U%'
                          ) 
                          and (p.tipo = 'BC' or coalesce(p.tiene_bien_comun, 0) = 1)
                         ) 
                 and not ((coalesce(p.tipo_abandono, '_') like '%F%' or
                           coalesce(p.tipo_abandono, '_') like '%S%'
                          ) 
                          and (coalesce(p.fin_periodo, 0) = 0 or p.fin_periodo >= e.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
                         )
               then 1 
               else 0
           end,
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa
      from predio p
      join proceso s
            on s.id = p.id_proceso
      join eac e
            on e.eac = s.eac
      join eac eb
            on eb.eac = p.eac_base
      left join contribucion c
            on c.id_proceso = s.id_catastro
           and c.rol = p.rol      
      left join cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
            on cab.moneda1 = eb.moneda
           and cab.moneda2 = e.moneda
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = e.moneda
           and cam.moneda2 = s.moneda

      left join proceso_tasa_2 tc
            on tc.id_proceso = p.id_proceso
           and tc.es_final = 1
           and tc.cod_comuna = p.cod_comuna
           and tc.cod_destino is null
      left join proceso_tasa_2 td
            on td.id_proceso = p.id_proceso
           and td.es_final = 1
           and td.cod_comuna is null
           and td.cod_destino = p.cod_destino
      left join proceso_tasa_2 t
            on t.id_proceso = p.id_proceso
           and t.es_final = 1
           and t.cod_comuna is null
           and t.cod_destino is null

      left join beneficio_adulto_mayor bam
            on bam.id_proceso = p.id_proceso
           and bam.rol = p.rol_actual
      left join brtmpnosne sne
            on sne.id_proceso = p.id_proceso
           and sne.rol = p.rol 
      left join brsimsobretasa n
            on n.id_proceso = p.id_proceso
           and n.rol = p.rol 
     where p.id_proceso = 425
       and p.tipo not in ('BC', 'PA');
