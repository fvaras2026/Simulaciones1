use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_cuota_base;
drop procedure if exists avaluo30.calcula_cuota_base_comuna;
drop procedure if exists avaluo30.calcula_cuota_base_pais;
drop procedure if exists avaluo30.calcula_cuota_base_todo;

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

        call calcula_cuota_base_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'calcula_cuota_base_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuota_base_comuna(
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
    declare l_cuota_base_minima decimal(8,0);
    declare l_ipc_eac decimal(9,6);

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_cuota_base') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_base');

    /*
    insert into av30_simulacion.cuota_base(
           id_proceso,
           rol,
           es_futuro,

           avaluo_anterior_moneda_eac,
           avaluo_exento_anterior_moneda_eac,
           avaluo_moneda_eac,
           avaluo_exento_moneda_eac,

           avaluo_anterior,
           avaluo_exento_anterior,
           cuota_comparacion,
           cuota_base_calc,

           avaluo,
           avaluo_exento,

           piso_avaluo_tasa1,
           tasa1,
           piso_avaluo_tasa2,
           tasa2)
    select s.id,
           p.rol,
           -- en EAC 13, predios con vigencia 2020 no son futuros, por eso la condicion
           case when (e.ano <= p.ano_vigencia_desde and (s.es_simulacion0 = 0 or coalesce(pp.es_simulacion0, 0) = 0)) or e.ano < p.ano_vigencia_desde then 1 else 0 end,

           -- avaluo vigente y simulado, moneda eac destino
           sag.avaluo,
           coalesce(sag.avaluo_exento, 0),
           a.avaluo,
           coalesce(ae.avaluo_exento, 0),

           -- avaluo vigente y cuota comparacion, moneda simulacion (giro)
           sag.avaluo                          * coalesce(cmdg.factor_actualizacion, 1),
           coalesce(sag.avaluo_exento, 0)      * coalesce(cmdg.factor_actualizacion, 1),
           coalesce(sag.cuota_sin_alza_gradual, 0)          * coalesce(cmdg.factor_actualizacion, 1),
           greatest(coalesce(sag.cuota_sin_alza_gradual, 0) * coalesce(cmdg.factor_actualizacion, 1),
                    coalesce(pp.cuota_base_minima, s.cuota_base_minima) * coalesce(ipc_cbm.factor_actualizacion, 1)),
           
           a.avaluo                          * coalesce(cmdg.factor_actualizacion, 1),
           coalesce(ae.avaluo_exento, 0)     * coalesce(cmdg.factor_actualizacion, 1),

           t.avaluo1,
           t.tasa1,
           t.avaluo2,
           t.tasa2

      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.catastro sc
            on sc.id = s.id_catastro
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
      join av30_catastro.catastro_cuota_sag ccs
            on ccs.id_catastro = s.id_catastro
      join av30_catastro.cuota_sag sag
            on sag.id_catastro_cuota_sag = ccs.id
           and sag.rol = p.rol
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.eac eb
            on eb.eac = p.eac_base
      join av30_param_giro.tasas t
            on t.id_proceso = s.id
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino = p.cod_destino
      left join av30_simulacion.predio_avaluo_exento ae
            on ae.id_proceso = s.id_avaluo
           and ae.rol = p.rol
      left join av30_general.cambio_moneda cmdg -- cambio moneda desde eac destino a moneda giro
            on cmdg.moneda1 = e.moneda
           and cmdg.moneda2 = coalesce(pp.moneda_simulacion, s.moneda_simulacion)
      left join av30_general.cambio_moneda ipc_cbm -- cambio moneda desde moneda cuota base minima a moneda giro
            on cmdg.moneda1 = pp.moneda_cuota_base_minima
           and cmdg.moneda2 = coalesce(pp.moneda_simulacion, s.moneda_simulacion)

     where s.id = p_id_proceso;
    */

    select coalesce(ipc.factor_actualizacion, 1)
      into l_ipc_eac
      from av30_proceso.proceso s
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      left join av30_general.cambio_moneda ipc -- cambio moneda desde moneda eac a moneda giro
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    select coalesce(ipc.factor_actualizacion, 1) * pp.cuota_base_minima
      into l_cuota_base_minima
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      left join av30_general.cambio_moneda ipc -- cambio moneda desde moneda cuota base minima a moneda giro
            on ipc.moneda1 = pp.moneda_cuota_base_minima
           and ipc.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    /*
    insert into av30_simulacion.cuota_base(
           id_proceso,
           rol,
           es_futuro,
           avaluo_anterior_moneda_eac,
           avaluo_exento_anterior_moneda_eac,
           avaluo_moneda_eac,
           avaluo_exento_moneda_eac,
           avaluo_anterior,
           avaluo_exento_anterior,
           cuota_comparacion,
           cuota_base_calc,
           avaluo,
           avaluo_exento,
           piso_avaluo_tasa1,
           tasa1,
           piso_avaluo_tasa2,
           tasa2,
           parte1,
           parte2)
    select id_proceso,
           rol,
           es_futuro,
           avaluo_anterior_moneda_eac,
           avaluo_exento_anterior_moneda_eac,
           avaluo_moneda_eac,
           avaluo_exento_moneda_eac,
           avaluo_anterior,
           avaluo_exento_anterior,
           cuota_comparacion,
           cuota_base_calc,
           avaluo,
           avaluo_exento,
           piso_avaluo_tasa1,
           tasa1,
           piso_avaluo_tasa2,
           tasa2,
           -- si piso_avaluo_tasa2 is null -> parte1 = max(0, avaluo_total - max(avaluo_exento, piso_avaluo_tasa1))
           greatest(0,
                    least(avaluo, coalesce(piso_avaluo_tasa2, avaluo))
                    - greatest(coalesce(avaluo_exento, 0), coalesce(piso_avaluo_tasa1, 0))),
           -- si piso_avaluo_tasa2 is null -> parte2 = max(0, avaluo_total - avaluo_total) = 0
           greatest(0,
                    avaluo
                    - greatest(coalesce(avaluo_exento, 0), coalesce(piso_avaluo_tasa2, avaluo)))
      from (
    select s.id as id_proceso,
           p.rol,
           -- en EAC 13, predios con vigencia 2020 no son futuros, por eso la condicion
           case when (e.ano <= p.ano_vigencia_desde and (s.es_simulacion0 = 0 or coalesce(pp.es_simulacion0, 0) = 0)) or e.ano < p.ano_vigencia_desde 
               then 1 
               else 0 
           end as es_futuro,
           -- avaluo vigente y simulado, moneda eac destino
           sag.avaluo as avaluo_anterior_moneda_eac,
           coalesce(sag.avaluo_exento, 0) as avaluo_exento_anterior_moneda_eac,
           a.avaluo as avaluo_moneda_eac,
           coalesce(ae.avaluo_exento, 0) as avaluo_exento_moneda_eac,
           -- avaluo vigente y cuota comparacion, moneda simulacion (giro)
           sag.avaluo                     * l_ipc_eac as avaluo_anterior,
           coalesce(sag.avaluo_exento, 0) * l_ipc_eac as avaluo_exento_anterior,
           coalesce(sag.cuota_sin_alza_gradual, 0)          * l_ipc_eac as cuota_comparacion,
           greatest(coalesce(sag.cuota_sin_alza_gradual, 0) * l_ipc_eac,
                    l_cuota_base_minima) as cuota_base_calc,
           a.avaluo                      * l_ipc_eac as avaluo,
           coalesce(ae.avaluo_exento, 0) * l_ipc_eac as avaluo_exento,
           t.avaluo1 as piso_avaluo_tasa1,
           t.tasa1,
           t.avaluo2 as piso_avaluo_tasa2,
           t.tasa2
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.catastro sc
            on sc.id = s.id_catastro
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
      join av30_catastro.catastro_cuota_sag ccs
            on ccs.id_catastro = s.id_catastro
      join av30_catastro.cuota_sag sag
            on sag.id_catastro_cuota_sag = ccs.id
           and sag.rol = p.rol
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_param_giro.tasas t
            on t.id_proceso = s.id
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino = p.cod_destino
      left join av30_simulacion.predio_avaluo_exento ae
            on ae.id_proceso = s.id_avaluo
           and ae.rol = p.rol
     where s.id = p_id_proceso) t;
    */

    insert into av30_simulacion.cuota_base(
           id_proceso,
           rol,
           es_futuro,
           avaluo_anterior,
           avaluo_exento_anterior,
           cuota_comparacion,
           cuota_base_calc
    )
    select s.id as id_proceso,
           p.rol,
           ps.es_futuro,
           -- avaluo vigente y cuota comparacion, moneda simulacion (giro)
           coalesce(sag.avaluo, 0)        * l_ipc_eac as avaluo_anterior,
           -- TODO: revisar, el avaluo exento anterior puede estar en diferentes monedas!
           coalesce(sag.avaluo_exento, 0) * l_ipc_eac as avaluo_exento_anterior,
           coalesce(sag.cuota_sin_alza_gradual, 0)          * l_ipc_eac as cuota_comparacion,
           greatest(coalesce(sag.cuota_sin_alza_gradual, 0) * l_ipc_eac,
                    l_cuota_base_minima) as cuota_base_calc
      from av30_proceso.proceso s
      join av30_catastro.catastro sc
            on sc.id = s.id_catastro
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id_avaluo
           and ps.rol = p.rol
      join av30_catastro.catastro_cuota_sag ccs
            on ccs.id_catastro = s.id_catastro
           and ccs.activo = 1 
      left join av30_catastro.cuota_sag sag
            on sag.id_catastro_cuota_sag = ccs.id
           and sag.rol = p.rol
     where s.id = p_id_proceso;
 
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_base');
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuota_base_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_cuota int;
    declare l_cuota_base_minima decimal(8,0);
    declare l_ipc_eac decimal(9,6);

    select coalesce(ipc.factor_actualizacion, 1)
      into l_ipc_eac
      from av30_proceso.proceso s
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      left join av30_general.cambio_moneda ipc -- cambio moneda desde moneda eac a moneda giro
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    select coalesce(ipc.factor_actualizacion, 1) * pp.cuota_base_minima
      into l_cuota_base_minima
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      left join av30_general.cambio_moneda ipc -- cambio moneda desde moneda cuota base minima a moneda giro
            on ipc.moneda1 = pp.moneda_cuota_base_minima
           and ipc.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    insert into av30_simulacion.cuota_base(
           id_proceso,
           rol,
           es_futuro,
           avaluo_anterior,
           avaluo_exento_anterior,
           cuota_comparacion,
           cuota_base_calc
    )
    select s.id as id_proceso,
           p.rol,
           ps.es_futuro,
           -- avaluo vigente y cuota comparacion, moneda simulacion (giro)
           coalesce(sag.avaluo, 0)        * l_ipc_eac as avaluo_anterior,
           -- TODO: revisar, el avaluo exento anterior puede estar en diferentes monedas!
           coalesce(sag.avaluo_exento, 0) * l_ipc_eac as avaluo_exento_anterior,
           coalesce(sag.cuota_sin_alza_gradual, 0)          * l_ipc_eac as cuota_comparacion,
           greatest(coalesce(sag.cuota_sin_alza_gradual, 0) * l_ipc_eac,
                    l_cuota_base_minima) as cuota_base_calc
      from av30_proceso.proceso s
      join av30_catastro.catastro sc
            on sc.id = s.id_catastro
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id_avaluo
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = ps.rol
           and p.tipo not in ('BC', 'PA')
      join av30_catastro.catastro_cuota_sag ccs
            on ccs.id_catastro = s.id_catastro
           and ccs.activo = 1 
      left join av30_catastro.cuota_sag sag
            on sag.id_catastro_cuota_sag = ccs.id
           and sag.rol = p.rol
     where s.id = p_id_proceso;
end;
//

delimiter ;
