use avaluo20;

delimiter ;
drop procedure if exists registra_cuota_comparacion;

delimiter //
create 
-- definer = jnavarro 
procedure registra_cuota_comparacion(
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
    -- SIM_PREDIO.CUOTA_BASE = max(CUOTA_COMPARACION, SIMULACION.CUOTA_BASE_MINIMA)
    -- SIM_PREDIO.CUOTA_SIN_BENEF_ALZA_GRADUAL= CN(AC simulacion, AT simulacion, AE simulacion, tasas simulacion) / 2
    -- SIM_CONTRIBUCION.CONTRIBUCION_NETA (considerando beneficio de alza gradual):
    --    CN[1] = min(SIM_PREDIO.CUOTA_SIN_BENEF_ALZA_GRADUAL, SIM_PREDIO.CUOTA_BASE * 1.25)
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

    declare l_calcula_avaluo_exento_habitacional int;

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion');

    -- TODO: falta calcular/registrar cont_cuota1_concepto, cont_cuota2_concepto

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion, update predio.avaluo_anterior_ajustado');

    update predio p
      join proceso s
            on s.id = p_id_proceso
      join eac
            on eac.eac = s.eac
      join eac eab
            on eab.eac = p.eac_base
      left join eac_tasa t
            on t.eac = p.eac_base
           and t.cod_comuna is null
           and t.cod_destino = 'H'
           and t.tasa = 0 
      left join cambio_moneda cab -- cambio moneda desde eac base a eac destino
            on cab.moneda1 = eab.moneda
           and cab.moneda2 = eac.moneda
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
       set avaluo_total_anterior_ajustado = p.avaluo_total_anterior 
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1),
           avaluo_exento_anterior_ajustado = 
               -- la multiplicacion por factor actualizacion puede factorizarse,
               -- extrayendose fuera del case, revisar esto cuando se haya clarificado
               -- la logica para destino habitacional
               case when coalesce(s.calcula_avaluo_exento_habitacional, 0) = 1
                          and p.tipo_avaluo_exento_anterior = 'HBTCN' 
                          and p.avaluo_total_anterior > t.hasta_avaluo
                         -- 2022/09/07: por ahora usamos factor actualizacion,
                         --             TODO: revisar esto en proximo reavaluo habitacional,
                         --                   al parecer la documentacion indica estas diferencias!
                         -- then p.avaluo_exento_anterior_calc * s.ipc_desde_creacion
                         then p.avaluo_exento_anterior_calc
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1)
                    when coalesce(s.calcula_avaluo_exento_habitacional, 0) = 1
                          and p.tipo_avaluo_exento_anterior = 'HBTCN' 
                         then p.avaluo_total_anterior
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1)
                    else p.avaluo_exento_anterior_calc
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1)
               end
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA');
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion, update predio.avaluo_anterior_ajustado');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion, update predio.cuota_comparacion, general');

    -- cuota comparacion es cuota anterior, actualizada
    update predio p
      join proceso s
            on s.id = p.id_proceso
      join eac
            on eac.eac = s.eac
      join contribucion c
            on c.id_proceso = s.id_catastro
           and c.rol = p.rol
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
       set p.cuota_comparacion = coalesce(c.cuota2, 0) * coalesce(cam.factor_actualizacion, 1)
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA');

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion, update predio.cuota_comparacion, general');

    -- se calcula cuota base = max(cuota_comparacion, cuota_base_minima)

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion, update predio.cuota_base');

    update predio p
      join proceso s
            on s.id = p_id_proceso
      join eac
            on eac.eac = s.eac
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
       -- set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima * s.ipc_desde_creacion)
       set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima * coalesce(cam.factor_actualizacion, 1))
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA');
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion, update predio.cuota_base');
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_cuota_comparacion');
end;
//

delimiter ;
