use avaluo20;

delimiter ;
-- drop function if exists cuota_sin_alza_gradual;
drop procedure if exists calcula_cuota_sin_alza_gradual;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_cuota_sin_alza_gradual(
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

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_cuota_sin_alza_gradual') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sin_alza_gradual');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sin_alza_gradual, update predio.cuota_sin_benef_alza_gradual, general');

    -- cuota sin beneficio de alza gradual para destino general
    update predio pr
      join (
    select p.rol,
           round(sum(t.tasa 
                     * (least(p.avaluo_total, 
                              coalesce(t.hasta_avaluo, p.avaluo_total)) 
                        - greatest(t.desde_avaluo, p.avaluo_exento))
                     )) sin_alza_gradual
      from predio p
      join proceso_tasa t
            on t.id_proceso = p.id_proceso
           and t.es_final = 1 
           and t.cod_comuna is null
           and t.cod_destino is null
           and t.desde_avaluo < p.avaluo_total
           and (t.hasta_avaluo is null or t.hasta_avaluo > p.avaluo_exento)
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA')
     group by p.rol) a
            on a.rol = pr.rol
       set pr.cuota_sin_benef_alza_gradual = coalesce(a.sin_alza_gradual, 0)
                                           * 0.01 -- tasas son porcentajes
                                           * 0.5  -- cuota semestral
     where pr.id_proceso = p_id_proceso
       and pr.cod_comuna = p_cod_comuna
       and pr.tipo not in ('BC', 'PA');

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sin_alza_gradual, update predio.cuota_sin_benef_alza_gradual, general');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sin_alza_gradual, update predio.cuota_sin_benef_alza_gradual, particular');

    -- cuota sin beneficio de alza gradual para destino particular
    update predio pr
      join (
    select p.rol,
           round(sum(t.tasa 
                     * (least(p.avaluo_total, 
                              coalesce(t.hasta_avaluo, p.avaluo_total)) 
                        - greatest(t.desde_avaluo, p.avaluo_exento))
                     )) sin_alza_gradual
      from predio p
      join proceso_tasa t
            on t.id_proceso = p.id_proceso
           and t.es_final = 1 
           and t.cod_comuna is null
           and t.cod_destino = p.cod_destino
           and t.desde_avaluo < p.avaluo_total
           and (t.hasta_avaluo is null or t.hasta_avaluo > p.avaluo_exento)
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA')
     group by p.rol) a
            on a.rol = pr.rol
      join proceso s
            on s.id = pr.id_proceso
      join eac
            on eac.eac = s.eac
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
       set pr.cuota_sin_benef_alza_gradual = coalesce(a.sin_alza_gradual, 0)
                                           * 0.01 -- tasas son porcentajes
                                           * 0.5  -- cuota semestral
                                           * coalesce(cam.factor_actualizacion, 1)
     where pr.id_proceso = p_id_proceso
       and pr.cod_comuna = p_cod_comuna
       and pr.tipo not in ('BC', 'PA');

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sin_alza_gradual, update predio.cuota_sin_benef_alza_gradual, particular');
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sin_alza_gradual');
end;
//

/*
create 
-- definer = jnavarro 
function cuota_sin_alza_gradual(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
-- TODO: poner al dia!
end;
//
*/

delimiter ;
