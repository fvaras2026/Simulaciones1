delimiter ;
drop procedure if exists prepara_calculo_contribuciones2;

delimiter //
create 
-- definer = jnavarro 
procedure prepara_calculo_contribuciones2(
    p_id_simulacion int
) modifies sql data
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

    -- se inicializa avaluo_exento_anterior_externo mientras no calculamos internamente de manera correcta
    -- (falta manejo de algunos codigos descritos en los comentarios en el algoritmo actual,
    --  falta tambien descartar las exenciones vencidas)
    -- TODO: llevar esto al insert original sobre sim_predio, 
    --       debe haber un join con sim_contribuciones en ese momento,
    --       tendria que ser mas eficiente que este update!!!
    update sim_predio p
      join sim_contribuciones2 c
            on c.id_simulacion = p_id_simulacion
           and c.rol = p.rol
       set p.avaluo_exento_anterior_externo = c.cnt_pre_avl_exe_ajus
     where p.id_simulacion = p_id_simulacion;
     
    -- se calcula cuota de comparacion (inicial)
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac_base e
            on e.eac = s.eac
           and e.eac_base = p.eac_base 
      join simulacion sant
            on sant.eac = p.eac_base
           and sant.es_final = 1 
      left join tasa_comuna t 
            on t.id_simulacion = p_id_simulacion
           and t.cod_comuna = p.cod_comuna_actual 
       set p.cuota_comparacion = 
               case when cod_destino = 'H' then
                        -- p.tasa_menor_anterior
                        coalesce(t.tasa, sant.tasa_menor)
                        * greatest(0, least(p.avaluo_total_anterior * e.factor_actualizacion, 
                                            s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion)
                                      -- TODO: el avaluo exento anterior debe multiplicarse por s.ipc_desde_creacion 
                                      --       cuando el tipo de avaluo exento es 3, y por e.factor_actualizacion
                                      --       en caso contrario; por ahora usamos p.avaluo_exento_anterior_externo,
                                      --       cargado desde BRMAECONTOT.txt
                                      -- - p.avaluo_exento_anterior * e.factor_actualizacion
                                      - coalesce(p.avaluo_exento_anterior_externo, 0) -- por ahora, cargado desde BRMAECONTOT.txt
                                  )
                      -- + p.tasa_mayor_anterior 
                      + coalesce(t.tasa, sant.tasa_mayor)
                        * greatest(0, p.avaluo_total_anterior * e.factor_actualizacion
                                      - greatest(s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion, 
                                      -- TODO: el avaluo exento anterior debe multiplicarse por s.ipc_desde_creacion 
                                      --       cuando el tipo de avaluo exento es 3, y por e.factor_actualizacion
                                      --       en caso contrario; por ahora usamos p.avaluo_exento_anterior_externo,
                                      --       cargado desde BRMAECONTOT.txt
                                      --           p.avaluo_exento_anterior * e.factor_actualizacion)
                                                 coalesce(p.avaluo_exento_anterior_externo, 0)) -- por ahora, cargado desde BRMAECONTOT.txt
                                  )
                    else
                        -- p.tasa_mayor_anterior 
                        coalesce(t.tasa, sant.tasa_mayor)
                        -- * (p.avaluo_total_anterior - p.avaluo_exento_anterior) 
                        -- * e.factor_actualizacion
                        * (p.avaluo_total_anterior * e.factor_actualizacion - coalesce(p.avaluo_exento_anterior_externo, 0))
                    end
                    * 0.01 -- tasas son porcentajes
                    * 0.5  -- cuota semestral
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'prepara_calculo_contribuciones2.update 1/2 finalizado');
    commit;

    -- se determina que predios tienen sobretasa
    update sim_predio p
      join brtmpnosne s
            on s.id_simulacion = p_id_simulacion
           and s.rol = p.rol 
      left join brsimsobretasa n
            on n.id_simulacion = p_id_simulacion
           and n.rol = p.rol 
       set p.hay_sobretasa = 1
     where p.id_simulacion = p_id_simulacion
       and p.cod_ubicacion = 'U'
       and n.id_simulacion is null
       and not ((coalesce(p.anulacion_sobretasa, '_') like '%T%' or
                 coalesce(p.anulacion_sobretasa, '_') like '%U%'
                ) 
                and (p.tipo = 'BC' or coalesce(p.tiene_bien_comun, 0) = 1)
               ) 
       and not ((coalesce(p.tipo_abandono, '_') like '%F%' or
                 coalesce(p.tipo_abandono, '_') like '%S%'
                ) 
                and (p.fin_sobretasa = 0 or p.fin_sobretasa >= 20221) -- por ahora en duro el ano, TODO: generalizar!
               ) 
       ;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'prepara_calculo_contribuciones2.update 2/2 finalizado');
    commit;
end;
//

delimiter ;
