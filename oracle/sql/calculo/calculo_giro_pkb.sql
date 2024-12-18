create or replace package body avl_calculo.calculo_giro_pkg as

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

procedure calcula_giro(
    p_id_calculo integer 
) is
begin
    calculo_giro_pkg.calcula_cuota_base(p_id_calculo);
    commit;
    calculo_giro_pkg.calcula_cuota_sin_alza_gradual(p_id_calculo);
    commit;
    calculo_giro_pkg.calcula_cuota_neta(p_id_calculo);
    commit;
    calculo_giro_pkg.calcula_sobretasa_100(p_id_calculo);
    commit;
    calculo_giro_pkg.calcula_sobretasa_025(p_id_calculo);
    commit;
    calculo_giro_pkg.genera_cuotas_semestrales(p_id_calculo);
    commit;
end calcula_giro;

procedure calcula_cuota_base(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.cuota_base(
           id_calculo,
           rol_cnp,
           es_futuro,
           avaluo_total_vigente,
           avaluo_exento_vigente,
           cuota_comparacion,
           cuota_base)
    select c.id,
           p.rol_cnp,
           -- en EAC 13, predios con vigencia 2020 no son futuros, por eso la condicion
           case when r.ano <= p.ano_inicio_vigencia
               then 1 
               else 0 
           end as es_futuro,
           -- avaluo vigente y cuota comparacion, moneda simulacion (giro)
           coalesce(ipc.ipc, 1) * coalesce(ga.avaluo_total, g.avaluo_total),
           coalesce(ipc.ipc, 1) * coalesce(ga.avaluo_exento, g.avaluo_exento),
           coalesce(ipc.ipc, 1) * coalesce(ga.cuota_sin_alza_gradual, g.cuota_sin_alza_gradual),
           greatest(coalesce(ipc.ipc, 1) 
                    * coalesce(ga.cuota_sin_alza_gradual, g.cuota_sin_alza_gradual),
                    coalesce(parm.cuota_base_minima, 0))
      from avl_calculo.calculo c
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.proceso pr
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac
            on eac.eac = r.eac
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.es_bien_comun = 0
           and p.es_predio_hijo = 0
      join avl_proceso.giro g
            on g.id_proceso = c.id_proceso
           and g.rol_cnp = p.rol_cnp
      left join avl_calculo.giro_vigente_actualizado ga
            on ga.id_calculo = c.id
           and ga.rol_cnp = p.rol_cnp
      left join avl_general.ipc ipc -- IPC desde moneda EAC a moneda giro
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = parm.moneda_operacion
     where c.id = p_id_calculo;
end calcula_cuota_base;

procedure calcula_cuota_sin_alza_gradual(
    p_id_calculo integer 
) is
begin
    -- TODO: ver si hay que omitir futuros

    -- calculo con tasa asociada a destino
    insert into avl_calculo.cuota_sin_alza_gradual (
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento,
           cuota_trimestral)
    select c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento,
           round( -- por ahora estamos redondeando en cuota semestral y trimestral,
                  -- por compatibilidad con version mysql
           sum((case when t.avaluo_hasta is null
                     then round(coalesce(ipc.ipc, 1) * a.avaluo_total)
                     else least(round(coalesce(ipc.ipc, 1) * a.avaluo_total), t.avaluo_hasta)
                end
                - greatest(t.avaluo_desde, coalesce(round(coalesce(ipc.ipc, 1) * e.avaluo_exento), 0)) 
               ) 
               * t.tasa 
               * 0.01) -- tasas son porcentajes
           -- * 0.25      -- cuota trimestral (por ahora redondeamos en la cuota semestral
                          --                   y luego nuevamente, en la trimestral,
                          --                   por compatibilidad con version mysql)
           * 0.5) -- cuota semestral 
           * 0.5  -- cuota trimestral
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac 
            on eac.eac = r.eac
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p 
            on p.id_proceso = c.id_proceso
           and p.es_bien_comun = 0
           and p.es_predio_hijo = 0 
      join avl_calculo.avaluo_total a 
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
      left join avl_calculo.avaluo_exento e 
            on e.id_calculo = c.id
           and e.rol_cnp = p.rol_cnp
      left join avl_general.ipc ipc 
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = parm.moneda_operacion
      join avl_param.tasa t 
            on t.id_param = parm.id_param_tasa
           and t.cod_destino = p.cod_destino 
           and t.avaluo_desde < a.avaluo_total
           and (t.avaluo_hasta is null or coalesce(e.avaluo_exento, 0) < t.avaluo_hasta)
           and t.tasa > 0
     where c.id = p_id_calculo
       and a.avaluo_total > coalesce(e.avaluo_exento, 0)
     group by c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento;

    -- calculo con tasa default, para predios con destinos sin tasas particularees
    insert into avl_calculo.cuota_sin_alza_gradual (
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento,
           cuota_trimestral)
    select c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento,
           round( -- por ahora estamos redondeando en cuota semestral y trimestral,
                  -- por compatibilidad con version mysql
           sum((case when t.avaluo_hasta is null
                     then round(coalesce(ipc.ipc, 1) * a.avaluo_total)
                     else least(round(coalesce(ipc.ipc, 1) * a.avaluo_total), t.avaluo_hasta)
                end
                - greatest(t.avaluo_desde, coalesce(round(coalesce(ipc.ipc, 1) * e.avaluo_exento), 0)) 
               ) 
               * t.tasa 
               * 0.01) -- tasas son porcentajes
           -- * 0.25      -- cuota trimestral (por ahora redondeamos en la cuota semestral
                          --                   y luego nuevamente, en la trimestral,
                          --                   por compatibilidad con version mysql)
           * 0.5) -- cuota semestral 
           * 0.5  -- cuota trimestral
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac 
            on eac.eac = r.eac
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p 
            on p.id_proceso = c.id_proceso
           and p.es_bien_comun = 0
           and p.es_predio_hijo = 0 
      join avl_calculo.avaluo_total a 
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
      left join avl_calculo.avaluo_exento e 
            on e.id_calculo = c.id
           and e.rol_cnp = p.rol_cnp
      left join avl_general.ipc ipc 
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = parm.moneda_operacion
      join avl_param.tasa t 
            on t.id_param = parm.id_param_tasa
           and t.cod_destino = '*'
           and t.avaluo_desde < a.avaluo_total
           and (t.avaluo_hasta is null or coalesce(e.avaluo_exento, 0) < t.avaluo_hasta)
           and t.tasa > 0
      left join avl_calculo.cuota_sin_alza_gradual sag
            on sag.id_calculo = c.id
           and sag.rol_cnp = p.rol_cnp
     where c.id = p_id_calculo
       and a.avaluo_total > coalesce(e.avaluo_exento, 0)
       and sag.rol_cnp is null
     group by c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento;
end calcula_cuota_sin_alza_gradual;

procedure calcula_cuota_neta(
    p_id_calculo integer 
) is
    l_num_cuotas integer;
    l_num_cuota integer;
begin
    insert into avl_calculo.cuota_neta(
           id_calculo,
           rol_cnp,
           num_cuota,
           monto)
    select c.id,
           cb.rol_cnp,
           1,
           case when cb.es_futuro = 1
                then cs.cuota_semestral
                else round(least(cs.cuota_semestral, 
                                 round(cb.cuota_base * (1 + eac.max_incremento_cuota_1))) 
                           / 2) 
                     * 2
           end
      from avl_calculo.calculo c
      join avl_proceso.proceso pr
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac
            on eac.eac = r.eac
      join avl_calculo.cuota_base cb 
            on cb.id_calculo = c.id
      join avl_calculo.cuota_sin_alza_gradual cs
            on cs.id_calculo = c.id
           and cs.rol_cnp = cb.rol_cnp
     where c.id = p_id_calculo;

    select s.numero_cuotas
      into l_num_cuotas
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.serie s 
            on s.codigo = r.cod_serie
     where c.id = p_id_calculo;

    l_num_cuota := 2;
    while l_num_cuota <= l_num_cuotas loop
        insert into avl_calculo.cuota_neta(
               id_calculo,
               rol_cnp,
               num_cuota,
               monto)
        select c.id,
               cb.rol_cnp,
               cn.num_cuota + 1,
               round(least(round(cn.monto * (1 + eac.max_incremento_cuota_n)), 
                           cs.cuota_semestral) 
                     / 2) 
               * 2
          from avl_calculo.calculo c
          join avl_proceso.proceso pr
                on pr.id = c.id_proceso
          join avl_eac.reavaluo r 
                on r.id = pr.id_reavaluo
          join avl_eac.eac eac
                on eac.eac = r.eac
          join avl_calculo.cuota_base cb 
                on cb.id_calculo = c.id
          join avl_calculo.cuota_sin_alza_gradual cs
                on cs.id_calculo = c.id
               and cs.rol_cnp = cb.rol_cnp
          join avl_calculo.cuota_neta cn
                on cn.id_calculo = c.id
               and cn.rol_cnp = cb.rol_cnp
               and cn.num_cuota = l_num_cuota - 1
         where c.id = p_id_calculo;

        l_num_cuota := l_num_cuota + 1;
    end loop;
end calcula_cuota_neta;

procedure calcula_sobretasa_025(
    p_id_calculo integer 
) is
    l_incluye_sobretasa_025 integer;
    l_cambio_tasa_habitacional number(20);
begin
    select s.incluye_sobretasa_025
      into l_incluye_sobretasa_025
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.serie s 
            on s.codigo = r.cod_serie
     where c.id = p_id_calculo;

    if l_incluye_sobretasa_025 = 1 then
        select max(t.avaluo_desde)
          into l_cambio_tasa_habitacional
          from avl_calculo.calculo c
          join avl_param.parametros parm 
                on parm.id = c.id_parametros
          join avl_param.tasa t
                on t.id_param = parm.id_param_tasa
               and t.cod_destino = 'H'
         where c.id = p_id_calculo;

        insert into avl_calculo.cuota_sobretasa_025(
               id_calculo,
               rol_cnp,
               monto)
        select c.id,
               cs.rol_cnp,
               round(
                   round(
                        0.00025               -- factor contribucion adicional
                        * greatest(cs.avaluo_total 
                                   - greatest(coalesce(cs.avaluo_exento, 0),
                                              case when p.cod_destino = 'H'
                                                   then coalesce(l_cambio_tasa_habitacional, 0)
                                                   else 0
                                              end
                                             ), 
                                   0)
                        / 2)                  -- obtiene cuota semestral
                   / 2) * 2                   -- redondea a par superior
          from avl_calculo.calculo c
          join avl_proceso.predio p 
                on p.id_proceso = c.id_proceso
          join avl_calculo.cuota_sin_alza_gradual cs
                on cs.id_calculo = c.id
               and cs.rol_cnp = p.rol_cnp
         where c.id = p_id_calculo;
    end if;
end calcula_sobretasa_025;

procedure calcula_sobretasa_100(
    p_id_calculo integer 
) is
    l_incluye_sobretasa_100 integer;
begin
    select s.incluye_sobretasa_100
      into l_incluye_sobretasa_100
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.serie s 
            on s.codigo = r.cod_serie
     where c.id = p_id_calculo;

    if l_incluye_sobretasa_100 = 1 then
        insert into avl_calculo.cuota_sobretasa_100(
               id_calculo,
               rol_cnp,
               monto)
        select c.id,
               p.rol_cnp,
               cs.cuota_semestral
          from avl_calculo.calculo c
          join avl_proceso.proceso pr 
                on pr.id = c.id_proceso
          join avl_eac.reavaluo r 
                on r.id = pr.id_reavaluo
          join avl_param.parametros parm 
                on parm.id = c.id_parametros
          join avl_proceso.predio p
                on p.id_proceso = c.id_proceso
          join avl_calculo.cuota_sin_alza_gradual cs
                on cs.id_calculo = c.id
               and cs.rol_cnp = p.rol_cnp
          left join avl_param.predio pss
                on pss.id_param = parm.id_param_predio_sin_sobretasa
               and pss.rol_cnp = p.rol_cnp
          left join avl_param.ubicacion u
                on u.id_param = parm.id_param_ubicacion
               and u.rol_cnp = p.rol_cnp
         where c.id = p_id_calculo
           and p.es_sne = 1
           and pss.rol_cnp is null
           and coalesce(u.cod_ubicacion, p.cod_ubicacion) = 'U'
           and not ((coalesce(p.anulacion_sobretasa, '_') like '%T%' or
                     coalesce(p.anulacion_sobretasa, '_') like '%U%'
                    ) 
                    and (p.es_bien_comun = 1 or coalesce(p.tiene_bien_comun, 0) = 1)
                   ) 
           and not ((coalesce(p.tipo_abandono, '_') like '%F%' or
                     coalesce(p.tipo_abandono, '_') like '%S%'
                    ) 
                    and (coalesce(p.fin_periodo_sobretasa, 0) = 0 or 
                         p.fin_periodo_sobretasa >= r.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
                   );
    end if;
end calcula_sobretasa_100;

procedure genera_cuotas_semestrales(
    p_id_calculo integer 
) is
begin
    -- casos adulto mayor
    insert into avl_calculo.cuota_semestral(
           id_calculo,
           rol_cnp,
           es_futuro,
           ano_eac,
           num_cuota,
           beneficio,
           cuota_neta_calc,
           sobretasa_100_calc,
           sobretasa_025_calc,
           cuota_neta,
           sobretasa_100,
           sobretasa_025)
    select c.id,
           cb.rol_cnp,
           cb.es_futuro,
           r.ano,
           cn.num_cuota,
           'AM', -- beneficio adulto mayor
           csag.cuota_semestral,
           coalesce(cs100.monto, 0),
           coalesce(cs025.monto, 0),
           bam.cuota_neta,
           bam.sobretasa_100,
           bam.sobretasa_025
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso 
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_param.parametros parm 
            on parm.id = c.id_parametros
      join avl_proceso.predio p 
            on p.id_proceso = c.id_proceso
      join avl_calculo.cuota_base cb
            on cb.id_calculo = c.id
           and cb.rol_cnp = p.rol_cnp
      join avl_calculo.cuota_sin_alza_gradual csag
            on csag.id_calculo = c.id
           and csag.rol_cnp = p.rol_cnp
      join avl_calculo.cuota_neta cn 
            on cn.id_calculo = c.id 
           and cn.rol_cnp = p.rol_cnp
           and cn.num_cuota = 1
      left join avl_calculo.cuota_sobretasa_100 cs100 
            on cs100.id_calculo = c.id 
           and cs100.rol_cnp = p.rol_cnp
      left join avl_calculo.cuota_sobretasa_025 cs025 
            on cs025.id_calculo = c.id 
           and cs025.rol_cnp = p.rol_cnp
      join avl_param.bam bam
            on bam.id_param = parm.id_param_bam
           and bam.rol_cnp = p.rol_cnp
     where c.id = p_id_calculo
       and bam.cuota_neta + bam.sobretasa_100 + bam.sobretasa_025
           < cn.monto + coalesce(cs100.monto, 0) + coalesce(cs025.monto, 0);

    -- casos no adulto mayor
    insert into avl_calculo.cuota_semestral(
           id_calculo,
           rol_cnp,
           es_futuro,
           ano_eac,
           num_cuota,
           beneficio,
           cuota_neta_calc,
           sobretasa_100_calc,
           sobretasa_025_calc,
           cuota_neta,
           sobretasa_100,
           sobretasa_025)
    select c.id,
           cb.rol_cnp,
           cb.es_futuro,
           r.ano,
           cn.num_cuota,
           case when cn.monto < csag.cuota_semestral then 'AG' else 'SB' end,
           csag.cuota_semestral,
           coalesce(cs100.monto, 0),
           coalesce(cs025.monto, 0),
           cn.monto,
           coalesce(cs100.monto, 0),
           coalesce(cs025.monto, 0)
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso 
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_proceso.predio p 
            on p.id_proceso = c.id_proceso
      join avl_calculo.cuota_base cb
            on cb.id_calculo = c.id
           and cb.rol_cnp = p.rol_cnp
      join avl_calculo.cuota_sin_alza_gradual csag
            on csag.id_calculo = c.id
           and csag.rol_cnp = p.rol_cnp
      join avl_calculo.cuota_neta cn 
            on cn.id_calculo = c.id 
           and cn.rol_cnp = p.rol_cnp
      left join avl_calculo.cuota_sobretasa_100 cs100 
            on cs100.id_calculo = c.id 
           and cs100.rol_cnp = p.rol_cnp
      left join avl_calculo.cuota_sobretasa_025 cs025 
            on cs025.id_calculo = c.id 
           and cs025.rol_cnp = p.rol_cnp
      left join avl_calculo.cuota_semestral cs
            on cs.id_calculo = c.id 
           and cs.rol_cnp = p.rol_cnp
           and cs.num_cuota = cn.num_cuota
     where c.id = p_id_calculo
       and cs.rol_cnp is null;
end genera_cuotas_semestrales;

end calculo_giro_pkg;
/

/*
verificacion cuota base:

-- oracle:
select count(*),
       sum(es_futuro),
       sum(avaluo_total_vigente),
       sum(avaluo_exento_vigente),
       sum(cuota_comparacion),
       sum(cuota_base)
  from avl_calculo.cuota_base cb
  left join admin.predio_omitido po 
        on po.rol_cnp = cb.rol_cnp
       and po.eliminado = 0
 where cb.id_calculo = 182
   and po.rol_cnp is null;

-- mysql:
select count(*),
      sum(cb.es_futuro),
      sum(cb.avaluo_anterior),
      sum(cb.avaluo_exento_anterior),
      sum(cb.cuota_comparacion),
      sum(cb.cuota_base_calc)
 from av30_proceso.proceso s
 join av30_catastro.predio p on p.id_catastro = s.id_catastro
 join av30_simulacion.cuota_base cb on cb.id_proceso = s.id and cb.rol = p.rol
 left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
where s.eac = '18'
  and s.simulacion = 18
  and po.rol is null;

verificacion cuota sin alza gradual:

-- oracle:
select count(*),
       sum(c.cuota_semestral)
  from avl_calculo.cuota_sin_alza_gradual c
  left join admin.predio_omitido po 
        on po.rol_cnp = c.rol_cnp
       and po.eliminado = 0
 where c.id_calculo = 183
   and po.rol_cnp is null;

-- mysql:
select count(*),
       sum(cb.es_futuro),
       sum(cb.avaluo_anterior),
       sum(cb.avaluo_exento_anterior),
       sum(cb.cuota_comparacion),
       sum(cb.cuota_base_calc),
       sum(cb.cuota_sag_semestral)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.cuota_base cb on cb.id_proceso = s.id and cb.rol = p.rol
  left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
 where s.eac = '18'
   and s.simulacion = 18
   and po.rol is null;

verificacion cuota neta:

-- oracle:
select count(*),
       sum(c.monto)
  from avl_calculo.cuota_neta c
  left join admin.predio_omitido po 
        on po.rol_cnp = c.rol_cnp
       and po.eliminado = 0
 where c.id_calculo = 183
   and po.rol_cnp is null;

-- mysql:
select count(*),
       sum(cs.neta_calc),
       sum(cs.neta)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.cuota_semestral cs on cs.id_proceso = s.id and cs.rol = p.rol
  left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
 where s.eac = '18'
   and s.simulacion = 18
   and po.rol is null;

verificacion sobretasa 0.25%:

-- oracle:
select count(*),
       sum(c.monto)
  from avl_calculo.cuota_sobretasa_025 c
  left join admin.predio_omitido po 
        on po.rol_cnp = c.rol_cnp
       and po.eliminado = 0
 where c.id_calculo = 183
   and po.rol_cnp is null;

-- mysql:
select count(*),
       sum(cs.adicional)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.cuota_semestral cs on cs.id_proceso = s.id and cs.rol = p.rol and cs.cuota = 1
  left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
 where s.eac = '18'
   and s.simulacion = 18
   and po.rol is null;

verificacion sobretasa 100%:

-- oracle:
select count(*),
       sum(c.monto)
  from avl_calculo.cuota_sobretasa_100 c
  left join admin.predio_omitido po 
        on po.rol_cnp = c.rol_cnp
       and po.eliminado = 0
 where c.id_calculo = 183
   and po.rol_cnp is null;

-- mysql:
select count(*),
       sum(cs.sobretasa)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.cuota_semestral cs on cs.id_proceso = s.id and cs.rol = p.rol and cs.cuota = 1
  left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
 where s.eac = '18'
   and s.simulacion = 18
   and po.rol is null;

verificacion contribuciones:

-- oracle:
select count(*),
       sum(c.cuota_total)
  from avl_calculo.cuota_semestral c
  left join admin.predio_omitido po 
        on po.rol_cnp = c.rol_cnp
       and po.eliminado = 0
 where c.id_calculo = 186
   and po.rol_cnp is null;

-- mysql:
select count(*),
       sum(cs.total)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.cuota_semestral cs on cs.id_proceso = s.id and cs.rol = p.rol
  left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
 where s.eac = '18'
   and s.simulacion = 18
   and po.rol is null; 
*/ 