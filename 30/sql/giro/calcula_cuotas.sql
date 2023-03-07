use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_cuotas;
drop procedure if exists avaluo30.calcula_cuotas_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_cuotas_pais(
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

    if tarea_cerrada(p_id_proceso, '0', 'calcula_cuotas_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'calcula_cuotas_pais');

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call calcula_cuotas(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'calcula_cuotas_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuotas(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- AT (avaluo total) = {SIM_PREDIO.AVALUO_TOTAL_ANTERIOR, SIM_PREDIO.AVALUO_TOTAL}
    -- AE (avaluo exento) = {SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO, SIM_PREDIO.AVALUO_EXENTO} (confirmar ajustado)
    -- AC (avaluo cambio tasa) = {SIMULACION.AVALUO_CAMBIO_TASA_ANTERIOR, SIMULACION.AVALUO_CAMBIO_TASA_PROYECTADO}
    -- T1 (tasa menor) = {EAC_BASE.TASA_MENOR, SIMULACION.TASA_MENOR} (se sobre-escribe con TASA_COMUNA.TASA, si comuna en TASA_COMUNA)
    -- T2 (tasa mayor) = {EAC_BASE.TASA_MAYOR, SIMULACION.TASA_MAYOR} (se sobre-escribe con TASA_COMUNA.TASA, si comuna en TASA_COMUNA)
    -- CN (contribucion neta anual) habitacional = T1 * max(0, min(AT, AC) - AE) + T2 * max(0, AT - max(AE, AC))
    -- CN (contribucion neta anual) no habitacional = T2 * (AT - AE) (para predios no habitacionales, se utiliza una tasa unica, registrada en  {EAC_BASE.TASA_MAYOR, SIMULACION.TASA_MAYOR})
    -- SIM_PREDIO.CUOTA_COMPARACION = CN(AC anterior, AT anterior, AE anterior ajustado, tasas anteriores) / 2 (la division por 2 es para obtener una cuota semestral)
    -- SIM_PREDIO.cuotas = max(CUOTA_COMPARACION, SIMULACION.cuotas_MINIMA)
    -- SIM_PREDIO.CUOTA_SIN_BENEF_ALZA_GRADUAL= CN(AC simulacion, AT simulacion, AE simulacion, tasas simulacion) / 2
    -- SIM_CONTRIBUCION.CONTRIBUCION_NETA (considerando beneficio de alza gradual):
    --    CN[1] = min(SIM_PREDIO.CUOTA_SIN_BENEF_ALZA_GRADUAL, SIM_PREDIO.cuotas * 1.25)
    --    CN[n (2..8)] = min(SIM_PREDIO.CUOTA_SIN_BENEF_ALZA_GRADUAL, CN[n-1] * 1.1)
    -- Para destinos no habitacionales, 8 semestres:
    --    SIM_CONTRIBUCION.CONTRIBUCION_ADICIONAL = (SIM_PREDIO.AVALUO_TOTAL - SIM_PREDIO.AVALUO_EXENTO) * 0.00025 / 2
    -- Para destinos habitacionales, 8 semestres:
    --    SIM_CONTRIBUCION.CONTRIBUCION_ADICIONAL = max(0, SIM_PREDIO.AVALUO_TOTAL - max(SIM_PREDIO.AVALUO_EXENTO, SIMULACION.AVALUO_CAMBIO_TASA)) * 0.00025 / 2
    -- Para predios en SOBRETASA_PREDIO, 8 semestres:
    --    SIM_CONTRIBUCION.CONTRIBUCION_SOBRETASA = SIM_PREDIO.CUOTA_SIN_BENEF_ALZA_GRADUAL
    -- Se registra SIM_CONTRIBUCION.*_BAM a partir de datos en BENEFICIO_ADULTO_MAYOR, y se toma valores minimos correspondientes, cuando existan datos BAM
    -- Se registra SIM_CONTRIBUCION.CONTRIBUCION_TOTAL = min(CONTRIBUCION_NETA, CONTRIBUCION_NETA_BAM) 
    --                                                 + min(CONTRIBUCION_ADICIONAL, CONTRIBUCION_ADICIONAL_BAM) 
    --                                                 + min(CONTRIBUCION_SOBRETASA, CONTRIBUCION_SOBRETASA_BAM)
    
    -- eac                | tasa menor | tasa mayor | cambio tasa | exencion habitacional | exencion pleno derecho
    --  11                |      0.933 |      1.088 |             |            36.845.717 |                199.931
    --  12 (eriazo - sne) |          X |      1.131 |                                    
    --  14                |      0.933 |      1.088 | 131.591.830 |            47.360.490 |                199.931

    declare l_cuota int;

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_cuotas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuotas');

    /*
    insert into contribucion(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           ano_eac,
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
           cuota_anterior_mbase,
           cuotas_minima_mbase,
           avaluo_total_mbase,
           avaluo_exento_mbase,
           tiene_sobretasa,
           cuota_neta_bam_mbase,
           cuota_adicional_bam_mbase,
           cuota_sobretasa_bam_mbase
           )
    select p_id_proceso,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           e.ano,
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

           -- p.avaluo_total_anterior,
           -- p.avaluo_exento_anterior,
           -- esto por ahora, dado que estamos dejando las contribuciones en moneda actual
           p.avaluo_total_anterior  * coalesce(cam.factor_actualizacion, 1),
           p.avaluo_exento_anterior * coalesce(cam.factor_actualizacion, 1),
           c.cuota_sin_alza_gradual,
           c.cuota2,
           s.cuotas_minima,
           -- p.avaluo_total,
           -- p.avaluo_exento,
           -- esto por ahora, dado que estamos dejando las contribuciones en moneda actual
           p.avaluo_total  * coalesce(cam.factor_actualizacion, 1),
           p.avaluo_exento * coalesce(cam.factor_actualizacion, 1),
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
      from proceso s
      join predio p
            on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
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
            on tc.id_proceso = s.id
           and tc.es_final = 1
           and tc.cod_comuna = p.cod_comuna
           and tc.cod_destino is null
      left join proceso_tasa_2 td
            on td.id_proceso = s.id
           and td.es_final = 1
           and td.cod_comuna is null
           and td.cod_destino = p.cod_destino
      left join proceso_tasa_2 t
            on t.id_proceso = s.id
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
           and n.rol = p.rol_actual
     where s.id = p_id_proceso;
    */

/*
    add cuota_sobretasa_calc decimal(20,0) as (
        case when tiene_sobretasa = 1 then cuota_sin_alza_gradual else 0 end),

    add cuota_sobretasa_calc_par decimal(20,0) as (    
        cuota_sobretasa_calc + mod(cuota_sobretasa_calc, 2)),
*/
    insert into giro_cuota(
           id_proceso,
           rol,
           ano_eac,
           cuota,
           sin_alza_gradual,
           neta_calc,
           adicional_calc,
           sobretasa_calc,
           neta_bam,
           adicional_bam,
           sobretasa_bam)
    select s.id,
           p.rol,
           eac.ano,
           1,
           
           -- cuota sin alza gradual
           sag.cuota_semestral,
           
           -- ontribucion neta calculada
           case when cb.es_futuro = 1
                then round(sag.cuota_semestral / 2) * 2
                else round(least(sag.cuota_semestral, round(cb.cuota_base * 1.25)) / 2) * 2
           end,
           
           -- contribucion adicional calculada
           round(
               round(
                   round(
                       0.00025            -- factor contribucion adicional
                       * greatest(0, cb.avaluo - greatest(cb.avaluo_exento, coalesce(cb.piso_avaluo_tasa2, 0))))
                   / 2)                   -- obtiene cuota semestral
               / 2) * 2,                  -- redondea a par superior

           -- sobretasa calculada
           case when sne.id_proceso is not null
                 and n.id_proceso is null
                 and coalesce(p.cod_ubicacion, pc.cod_ubicacion) = 'U'
                 and not ((coalesce(pc.anulacion_sobretasa, '_') like '%T%' or
                           coalesce(pc.anulacion_sobretasa, '_') like '%U%'
                          ) 
                          and (p.tipo = 'BC' or coalesce(pc.tiene_bien_comun, 0) = 1)
                         ) 
                 and not ((coalesce(pc.tipo_abandono, '_') like '%F%' or
                           coalesce(pc.tipo_abandono, '_') like '%S%'
                          ) 
                          and (coalesce(pc.fin_periodo, 0) = 0 or pc.fin_periodo >= eac.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
                         )
               then round(sag.cuota_semestral / 2) * 2
               else 0
           end,

           -- beneficio adulto mayor
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa
      from proceso s
      join eac
            on eac.eac = s.eac
      join predio p
            on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
      join cat_predio pc
            on pc.id_proceso = s.id_catastro
           and pc.rol = p.rol 
           and pc.cod_comuna = p_cod_comuna
      join giro_cuota_base cb
            on cb.id_proceso = s.id
           and cb.rol = p.rol 
      join giro_cuota_sag sag
            on sag.id_proceso = s.id
           and sag.rol = p.rol 

      left join beneficio_adulto_mayor bam
            on bam.id_proceso = p.id_proceso
           and bam.rol = pc.rol_actual
      left join sne
            on sne.id_proceso = p.id_proceso
           and sne.rol = p.rol 
      left join sin_sobretasa n
            on n.id_proceso = p.id_proceso
           and n.rol = pc.rol_actual

     where s.id = p_id_proceso;
    
    set l_cuota = 2;
    while l_cuota <= 2 do -- TODO: parametrizar num cuotas
        insert into giro_cuota (
               id_proceso,
               rol,
               ano_eac,
               cuota,
               sin_alza_gradual,
               neta_calc,
               adicional_calc,
               sobretasa_calc)
        select c.id_proceso,
               c.rol,
               c.ano_eac,
               c.cuota + 1,
               c.sin_alza_gradual,
               round(least(round(c.neta_calc * 1.1), c.sin_alza_gradual) / 2) * 2, 
               c.adicional_calc,
               c.sobretasa_calc
          from proceso s
          join eac
                on eac.eac = s.eac
          join cat_predio p
                on p.id_proceso = s.id_catastro
               and p.cod_comuna = p_cod_comuna
          join giro_cuota c
                on c.id_proceso = s.id
               and c.rol = p.rol
               and c.cuota = l_cuota - 1
         where s.id = p_id_proceso;

        set l_cuota = l_cuota + 1;
    end while;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuotas');
end;
//

delimiter ;
