use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_cuota_base;
drop procedure if exists avaluo30.calcula_cuota_base_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_cuota_base_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_proceso, '0', 'calcula_cuota_base_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'calcula_cuota_base_pais');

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

        call calcula_cuota_base(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'calcula_cuota_base_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuota_base(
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

    declare l_cuota int;

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_cuota_base') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_base');

    insert into av30_simulacion.cuota_base(
           id_proceso,
           rol,
           es_futuro,

           avaluo_anterior,
           avaluo_exento_anterior,
           cuota_comparacion,
           cuota_base,
           
           avaluo,
           avaluo_exento,

           piso_avaluo_tasa1,
           tasa1,
           piso_avaluo_tasa2,
           tasa2)
    select s.id,
           p.rol,
           case when e.ano <= p.ano_vigencia_desde then 1 else 0 end,

           p.avaluo                      * coalesce(cmvd.factor_actualizacion, 1) * coalesce(cmdg.factor_actualizacion, 1),
           coalesce(p.avaluo_exento, 0)  * coalesce(cmvd.factor_actualizacion, 1) * coalesce(cmdg.factor_actualizacion, 1),
           -- cuota_comparacion = catastro.cuota_sin_alza_gradual
           c.cuota_sin_alza_gradual      * coalesce(cmgg.factor_actualizacion, 1),
           -- cuota_base = max(cuota_comparacion, cuota_base_minima)),
           greatest(c.cuota_sin_alza_gradual * coalesce(cmgg.factor_actualizacion, 1), 
                    s.cuota_base_minima * coalesce(cmdg.factor_actualizacion, 1)),
           
           a.avaluo                      * coalesce(cmdg.factor_actualizacion, 1),
           coalesce(ae.avaluo_exento, 0) * coalesce(cmdg.factor_actualizacion, 1),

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
           end

      from av30_proceso.proceso s
      join av30_proceso.proceso sc
            on sc.id = s.id_catastro
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = coalesce(s.id_avaluo, s.id)
           and a.rol = p.rol
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.eac eb
            on eb.eac = p.eac_base
      left join av30_simulacion.predio_avaluo_exento ae
            on ae.id_proceso = coalesce(s.id_avaluo, s.id)
           and ae.rol = p.rol
      left join av30_catastro.giro c
            on c.id_proceso = s.id_catastro
           and c.rol = p.rol

      left join av30_general.cambio_moneda cmvd -- cambio moneda desde eac vigente a eac destino
            on cmvd.moneda1 = eb.moneda
           and cmvd.moneda2 = e.moneda
      left join av30_general.cambio_moneda cmdg -- cambio moneda desde eac destino a moneda giro
            on cmdg.moneda1 = e.moneda
           and cmdg.moneda2 = s.moneda_simulacion
      left join av30_general.cambio_moneda cmgg -- cambio moneda desde giro catastro a moneda giro
            on cmgg.moneda1 = sc.moneda_simulacion
           and cmgg.moneda2 = s.moneda_simulacion

      left join av30_param_giro.tasas tc
            on tc.id_proceso = s.id
           and tc.es_final = 1
           and tc.cod_comuna = p.cod_comuna
           and tc.cod_destino is null
      left join av30_param_giro.tasas td
            on td.id_proceso = s.id
           and td.es_final = 1
           and td.cod_comuna is null
           and td.cod_destino = p.cod_destino
      left join av30_param_giro.tasas t
            on t.id_proceso = s.id
           and t.es_final = 1
           and t.cod_comuna is null
           and t.cod_destino is null

     where s.id = p_id_proceso;
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_base');
end;
//

delimiter ;
