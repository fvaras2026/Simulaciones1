delimiter ;
drop procedure if exists calcula_contribuciones_rango_avaluo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_contribuciones_rango_avaluo(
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

    -- se calcula cuota de comparacion (inicial)
    insert into sim_contribuciones2(
           id_simulacion,
           rol,
           cod_comuna_actual,
           ano_vigencia_desde,
           cod_destino,

           cnt_reav_avl_total,
           cnt_reav_avl_exento,
           cnt_reav_avl_afecto,
           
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
           p.cod_comuna_actual,
           p.ano_vigencia_desde,           
           p.cod_destino,

           p.avaluo_total,
           p.avaluo_exento,
           p.avaluo_total - p.avaluo_exento,
           
           p.cuota_comparacion,
           greatest(p.cuota_comparacion, s.cuota_base_minima * s.ipc_desde_creacion),
           -1,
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
            on bam.id_simulacion = coalesce(s.id_simulacion_avaluo, s.id)
           and bam.rol = p.rol_actual
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib2_cambio_tasa.insert contrib finalizado');
    
    -- tasa general
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna is null
           and t.cod_destino is null
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;
           
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib2_cambio_tasa.update tasa general finalizado');
    commit;

    -- tasa por destino (por ahora opera para habitacional)
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna is null
           and t.cod_destino = c.cod_destino
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib2_cambio_tasa.update tasa destino finalizado');
    commit;

    -- tasa por comuna
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna = c.cod_comuna_actual
           and t.cod_destino is null
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib2_cambio_tasa.update tasa comuna finalizado');
    commit;

    -- tasa por comuna y destino
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna = c.cod_comuna_actual
           and t.cod_destino = c.cod_destino
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib2_cambio_tasa.update tasa comuna y destino finalizado');
    commit;
end;
//

delimiter ;

/*
prueba:

    call calcula_contribuciones_rango_avaluo(101);

*/
