delimiter ;
drop procedure if exists calcula_contrib2_cambio_tasas;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_contrib2_cambio_tasas(
    p_id_simulacion_avaluo int,
    p_tasa_menor decimal(5,3),
    p_tasa_mayor decimal(5,3),
    p_avaluo_cambio_tasa decimal(20,0),
    inout p_simulacion int,
    out p_id_simulacion int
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

    if p_simulacion is null then
        select coalesce(max(s.simulacion), 0) + 1
          into p_simulacion
          from simulacion s
          join simulacion base
                on base.id = p_id_simulacion_avaluo
               and base.eac = s.eac;
    end if;

    insert into simulacion(
           id_simulacion_avaluo,
           eac,
           origen,
           simulacion,
           tipo,
           es_final,
           descripcion,
           fecha_creacion,
           fecha_proceso,
           max_incremento_cuota_1,
           max_incremento_cuota_anual,
           factor_contribucion_adicional,
           tasa_menor,
           tasa_mayor,
           cuota_base_minima,
           ipc_desde_creacion,
           factor_pc,
           factor_linea_terreno,
           factor_linea_construccion,
           piso_ref,
           uf,
           avaluo_exento_hab_anterior,
           avaluo_cambio_tasa_anterior,
           avaluo_exento_hab_indicado,
           avaluo_cambio_tasa_indicado
           )
    select s.id,
           s.eac,
           'A', -- origen
           p_simulacion,
           'T',
           0,
           'simulacion cambio de tasas',
           now(),
           sysdate(), -- revisar esto!
           s.max_incremento_cuota_1,
           s.max_incremento_cuota_anual,
           s.factor_contribucion_adicional,
           coalesce(p_tasa_menor, s.tasa_menor),
           coalesce(p_tasa_mayor, s.tasa_mayor),
           s.cuota_base_minima,
           s.ipc_desde_creacion,
           s.factor_pc,
           s.factor_linea_terreno,
           s.factor_linea_construccion,
           s.piso_ref,
           s.uf,
           s.avaluo_exento_hab_anterior,
           s.avaluo_cambio_tasa_anterior,
           s.avaluo_exento_hab,
           coalesce(p_avaluo_cambio_tasa, s.avaluo_cambio_tasa)
      from simulacion s
     where s.id = p_id_simulacion_avaluo;

    -- se obtiene id simulacion insertada
    set p_id_simulacion = last_insert_id();

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib2_cambio_tasa.insert simulacion finalizado');
    commit;

    -- se calcula cuota de comparacion (inicial) y cuota sin beneficio alza gradual (tope)
    insert into sim_contribuciones2(
           id_simulacion,
           rol,
           cnt_pre_cuota_compara, 
           cnt_pre_cbase,
           cont_sin_benef_alza_gradual,
           cont_adicional,
           hay_sobretasa,
           cont_neta_bam,
           cont_adicional_bam,
           cont_sobretasa_bam
           )
    select s.id,
           p.rol,
           p.cuota_comparacion,
           greatest(p.cuota_comparacion, s.cuota_base_minima * s.ipc_desde_creacion),
           case when p.cod_destino = 'H' then
                     s.tasa_menor 
                     * greatest(0, least(p.avaluo_total, s.avaluo_cambio_tasa) - p.avaluo_exento)
                   + s.tasa_mayor 
                     * greatest(0, p.avaluo_total - greatest(s.avaluo_cambio_tasa, p.avaluo_exento))
                else
                     s.tasa_mayor * (p.avaluo_total - p.avaluo_exento)
                end
                * 0.01 -- tasas son porcentajes
                * 0.5, -- cuota semestral
           coalesce(s.factor_contribucion_adicional, 0.00025)
                * 0.5                -- cuota semestral
                * case when p.cod_destino = 'H' then
                      greatest(0, p.avaluo_total - greatest(p.avaluo_exento, s.avaluo_cambio_tasa))
                  else
                      p.avaluo_total - p.avaluo_exento
                  end,
           p.hay_sobretasa,
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa
      from sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac e 
            on e.eac = s.eac
      left join beneficio_adulto_mayor bam
            on bam.id_simulacion = p_id_simulacion_avaluo
           and bam.rol = p.rol_actual
     where p.id_simulacion = p_id_simulacion_avaluo
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib2_cambio_tasa.insert contrib finalizado');
    commit;
end;
//

delimiter ;

/*
prueba:

    call calcula_contrib2_cambio_tasas(
        101,
        1.2,
        1.4,
        null,
        @simulacion_ley,
        @id_simulacion_ley);

    call calcula_contrib2_cambio_tasas(
        101,
        0.981,
        1.145,
        null,
        @simulacion_ley1,
        @id_simulacion_ley1);

    call calcula_contrib2_cambio_tasas(
        101,
        0.952,
        1.111,
        null,
        @simulacion_ley2,
        @id_simulacion_ley2);

    call calcula_contrib2_cambio_tasas(
        94,
        0.893,
        1.042,
        169006282,
        @simulacion,
        @id_simulacion);

    call calcula_contrib2_cambio_tasas(
        94,
        0.88,
        1.027,
        null,
        @simulacion_94,
        @id_simulacion_94);

    call calcula_contrib2_cambio_tasas(
        53,
        1.2,
        1.4,
        null,
        @simulacion_ley,
        @id_simulacion_ley);

*/
