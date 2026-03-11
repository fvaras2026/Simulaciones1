use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_cuota_sag;
drop procedure if exists avaluo30.calcula_cuota_sag_comuna;
drop procedure if exists avaluo30.calcula_cuota_sag_pais;
drop procedure if exists avaluo30.calcula_cuota_sag_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_cuota_sag_pais(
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

    if tarea_cerrada(p_id_proceso, '0', 'calcula_cuota_sag_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'calcula_cuota_sag_pais');

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_cuota_sag_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'calcula_cuota_sag_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuota_sag_comuna(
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

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_cuota_sag, predios habitacionales') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sag, predios habitacionales');

    insert into av30_simulacion.cuota_sag(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento,
           cuota_trimestral
    )
    select s.id,
           p.rol,
           a.avaluo,
           coalesce(e.avaluo_exento, 0),
           round(sum(0.01 -- tasas son porcentuales
                   * t.tasa
                   * (least(
                          a.avaluo,
                          coalesce(t.avaluo_hasta, a.avaluo)
                      )
                      - 
                      greatest(
                          t.avaluo_desde,
                          coalesce(e.avaluo_exento, 0)
                      )
                     ) -- fin de diferencia: a.avaluo - greatest(t.avaluo_desde, e.avaluo_exento)
                 ) -- fin de sum
                 * 0.25 -- cuota trimestral
           ) -- fin de round
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna 
           and p.cod_destino = 'H'        -- destino habitacional (p.otro aplica solo a exencion, no a tasas)
           and p.tipo not in ('BC', 'PA') -- omitimos bienes comunes y partes
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
      left join av30_simulacion.predio_avaluo_exento e
            on e.id_proceso = s.id_avaluo
           and e.rol = p.rol
      join av30_simulacion.tasas t
            on t.id_proceso = s.id
           and t.eac = case when coalesce(pp.es_simulacion0, 0) = 0 then s.eac else p.eac_base end
           and t.cod_destino = 'H'
           and t.tasa > 0
           and (t.avaluo_desde < a.avaluo)
           and (t.avaluo_hasta is null or coalesce(e.avaluo_exento, 0) < t.avaluo_hasta)
     where s.id = p_id_proceso
       and a.avaluo > coalesce(e.avaluo_exento, 0)
     group by 1, 2, 3, 4;
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sag, predios habitacionales');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sag, predios no habitacionales');

    insert into av30_simulacion.cuota_sag(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento,
           cuota_trimestral
    )
    select s.id,
           p.rol,
           a.avaluo,
           coalesce(e.avaluo_exento, 0),
           round(sum(0.01 -- tasas son porcentuales
                   * t.tasa
                   * (least(
                          a.avaluo,
                          coalesce(t.avaluo_hasta, a.avaluo)
                      )
                      - 
                      greatest(
                          t.avaluo_desde,
                          coalesce(e.avaluo_exento, 0)
                      )
                     ) -- fin de diferencia: a.avaluo - greatest(t.avaluo_desde, e.avaluo_exento)
                 ) -- fin de sum
                 -- el calculo de IPC pasa a ejecutarse luego del calculo de la cuota
                 -- * coalesce(ipc.factor_actualizacion, 1)
                 * 0.25 -- cuota trimestral
           ) -- fin de round
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna 
           and p.cod_destino <> 'H'
           and p.tipo not in ('BC', 'PA')
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
      left join av30_simulacion.predio_avaluo_exento e
            on e.id_proceso = s.id_avaluo
           and e.rol = p.rol
      join av30_simulacion.tasas t
            on t.id_proceso = s.id
           and t.eac = case when coalesce(pp.es_simulacion0, 0) = 0 then s.eac else p.eac_base end
           and t.cod_destino = '*'
           -- predio con destino no habitacional
           and t.tasa > 0
           and (t.avaluo_desde < a.avaluo)
           and (t.avaluo_hasta is null or coalesce(e.avaluo_exento, 0) < t.avaluo_hasta)
      left join av30_simulacion.cuota_sag sag
            on sag.id_proceso = s.id
           and sag.rol = p.rol
     where s.id = p_id_proceso
       and a.avaluo > coalesce(e.avaluo_exento, 0)
       and sag.rol is null
     group by 1, 2, 3, 4;
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_sag, predios no habitacionales');
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuota_sag_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_cuota int;

    insert into av30_simulacion.cuota_sag(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento,
           cuota_trimestral
    )
    select s.id,
           p.rol,
           a.avaluo,
           coalesce(e.avaluo_exento, 0),
           round(sum(0.01 -- tasas son porcentuales
                   * t.tasa
                   * (least(
                          a.avaluo,
                          coalesce(t.avaluo_hasta, a.avaluo)
                      )
                      - 
                      greatest(
                          t.avaluo_desde,
                          coalesce(e.avaluo_exento, 0)
                      )
                     ) -- fin de diferencia: a.avaluo - greatest(t.avaluo_desde, e.avaluo_exento)
                 ) -- fin de sum
                 * 0.25 -- cuota trimestral
           ) -- fin de round
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_destino = 'H'        -- destino habitacional (p.otro aplica solo a exencion, no a tasas)
           and p.tipo not in ('BC', 'PA') -- omitimos bienes comunes y partes
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
      left join av30_simulacion.predio_avaluo_exento e
            on e.id_proceso = s.id_avaluo
           and e.rol = p.rol
      join av30_simulacion.tasas t
            on t.id_proceso = s.id
           and t.eac = case when coalesce(pp.es_simulacion0, 0) = 0 then s.eac else p.eac_base end
           and t.cod_destino = 'H'
           and t.tasa > 0
           and (t.avaluo_desde < a.avaluo)
           and (t.avaluo_hasta is null or coalesce(e.avaluo_exento, 0) < t.avaluo_hasta)
     where s.id = p_id_proceso
       and a.avaluo > coalesce(e.avaluo_exento, 0)
     group by 1, 2, 3, 4;
    
    insert into av30_simulacion.cuota_sag(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento,
           cuota_trimestral
    )
    select s.id,
           p.rol,
           a.avaluo,
           coalesce(e.avaluo_exento, 0),
           round(sum(0.01 -- tasas son porcentuales
                   * t.tasa
                   * (least(
                          a.avaluo,
                          coalesce(t.avaluo_hasta, a.avaluo)
                      )
                      - 
                      greatest(
                          t.avaluo_desde,
                          coalesce(e.avaluo_exento, 0)
                      )
                     ) -- fin de diferencia: a.avaluo - greatest(t.avaluo_desde, e.avaluo_exento)
                 ) -- fin de sum
                 -- el calculo de IPC pasa a ejecutarse luego del calculo de la cuota
                 -- * coalesce(ipc.factor_actualizacion, 1)
                 * 0.25 -- cuota trimestral
           ) -- fin de round
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_destino <> 'H'
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
      left join av30_simulacion.predio_avaluo_exento e
            on e.id_proceso = s.id_avaluo
           and e.rol = p.rol
      join av30_simulacion.tasas t
            on t.id_proceso = s.id
           and t.eac = case when coalesce(pp.es_simulacion0, 0) = 0 then s.eac else p.eac_base end
           and t.cod_destino = '*'
           -- predio con destino no habitacional
           and t.tasa > 0
           and (t.avaluo_desde < a.avaluo)
           and (t.avaluo_hasta is null or coalesce(e.avaluo_exento, 0) < t.avaluo_hasta)
      left join av30_simulacion.cuota_sag sag
            on sag.id_proceso = s.id
           and sag.rol = p.rol
     where s.id = p_id_proceso
       and a.avaluo > coalesce(e.avaluo_exento, 0)
       and sag.rol is null
     group by 1, 2, 3, 4;
end;
//

delimiter ;
