delimiter ;
drop procedure if exists calcula_contribuciones2;
drop procedure if exists calcula_contribuciones2_rol;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_contribuciones2(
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
    
    declare l_cuota int;
    declare l_max_incremento_cuota_anual decimal(5,3);

    -- se calcula cuota de comparacion (inicial) y cuota sin beneficio alza gradual (tope)
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac_base e
            on e.eac = s.eac
           and e.eac_base = p.eac_base 
       set p.cuota_comparacion = 
               case when cod_destino = 'H' then
                        p.tasa_menor_anterior
                        * 0.01
                        * greatest(0, least(p.avaluo_total_anterior * e.factor_actualizacion, s.avaluo_cambio_tasa_anterior)
                                      - p.avaluo_exento_anterior_ajustado
                                  )
                      + p.tasa_mayor_anterior 
                        * 0.01
                        * greatest(0, p.avaluo_total_anterior * e.factor_actualizacion
                                      - greatest(s.avaluo_cambio_tasa_anterior, p.avaluo_exento_anterior_ajustado)
                                  )
                    else
                        p.tasa_mayor_anterior 
                        * 0.01
                        * (p.avaluo_total_anterior * e.factor_actualizacion - p.avaluo_exento_anterior_ajustado)
                    end
                    * 0.5, -- cuota semestral
               /* creo que esto seria lo logico 
               case when cod_destino = 'H' then
                        p.tasa_menor_anterior
                        * 0.01
                        * greatest(0, least(p.avaluo_total_anterior, s.avaluo_cambio_tasa_anterior)
                                       - p.avaluo_exento_anterior_ajustado
                                  )
                        * e.factor_actualizacion
                      + p.tasa_mayor_anterior 
                        * 0.01
                        * greatest(0, p.avaluo_total_anterior
                                      - greatest(s.avaluo_cambio_tasa_anterior, p.avaluo_exento_anterior_ajustado)
                                  )
                        * e.factor_actualizacion
                    else
                        p.tasa_mayor_anterior 
                        * 0.01
                        * (p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado)
                        * e.factor_actualizacion
                    end
                    * 0.5, -- cuota semestral
               */
           p.cuota_sin_benef_alza_gradual =
               case when cod_destino = 'H' then
                        p.tasa_menor 
                        * 0.01
                        * greatest(0, least(p.avaluo_total, s.avaluo_cambio_tasa) - p.avaluo_exento)
                      + p.tasa_mayor 
                        * 0.01
                        * greatest(0, p.avaluo_total - greatest(s.avaluo_cambio_tasa, p.avaluo_exento))
                    else
                        p.tasa_mayor * 0.01 * (p.avaluo_total - p.avaluo_exento)
                    end
                    * 0.5 -- cuota semestral
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.update 1/3 finalizado');
    commit;

    -- se calcula cuota base = max(cuota_comparacion, cuota_base_minima)
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
       set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima)
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.update 2/3 finalizado');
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
       and n.id_simulacion is null
       and coalesce(p.anulacion_sobretasa, '_') not in ('T', 'U')
       and not (coalesce(p.tipo_abandono, '_') in ('F', 'S') and 
                p.fin_sobretasa >= 20221 /* por ahora en duro el ano, TODO: generalizar! */);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.update 3/3 finalizado');
    commit;

    -- se obtiene maximo incremento de cuota anual
    select coalesce(max_incremento_cuota_anual, 0.1)
      into l_max_incremento_cuota_anual
      from simulacion s
     where s.id = p_id_simulacion;

    insert into sim_contribuciones2(
           id_simulacion,
           rol,
           cont_sin_benef_alza_gradual,
           cont_adicional,
           cont_sobretasa,
           cont_neta_bam,
           cont_adicional_bam,
           cont_sobretasa_bam,
           cont_neta_1,
           cont_neta_2
           )
    select p.id_simulacion,
           p.rol,
           p.cuota_sin_benef_alza_gradual,
           coalesce(s.factor_contribucion_adicional, 0.00025)
               * 0.5                -- cuota semestral
               * case when p.cod_destino = 'H' then
                     greatest(0, p.avaluo_total - greatest(p.avaluo_exento, s.avaluo_cambio_tasa))
                 else
                     p.avaluo_total - p.avaluo_exento
                 end,
           case when p.hay_sobretasa = 1 then p.cuota_sin_benef_alza_gradual else 0 end,
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa,
           least(p.cuota_sin_benef_alza_gradual, p.cuota_base * (1 + coalesce(s.max_incremento_cuota_1, 0.25))),
           least(
               least(p.cuota_sin_benef_alza_gradual, 
                     p.cuota_base * (1 + coalesce(s.max_incremento_cuota_1, 0.25))) 
               * (1 + l_max_incremento_cuota_anual), 
               p.cuota_sin_benef_alza_gradual)
      from sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac e 
            on e.eac = s.eac
      left join beneficio_adulto_mayor bam
            on bam.id_simulacion = p_id_simulacion
           and bam.rol = p.rol
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.insert finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure calcula_contribuciones2_rol(
    p_id_simulacion int,
    p_rol varchar(15)
) modifies sql data
begin
    declare l_cuota int;
    declare l_max_incremento_cuota_anual decimal(5,3);

    -- se calcula cuota de comparacion (inicial) y cuota sin beneficio alza gradual (tope)
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac_base e
            on e.eac = s.eac
           and e.eac_base = p.eac_base 
       set p.cuota_comparacion = 
               case when cod_destino = 'H' then
                        p.tasa_menor_anterior
                        * 0.01
                        * greatest(0, least(p.avaluo_total_anterior * e.factor_actualizacion, s.avaluo_cambio_tasa_anterior)
                                      - p.avaluo_exento_anterior_ajustado
                                  )
                      + p.tasa_mayor_anterior 
                        * 0.01
                        * greatest(0, p.avaluo_total_anterior * e.factor_actualizacion
                                      - greatest(s.avaluo_cambio_tasa_anterior, p.avaluo_exento_anterior_ajustado)
                                  )
                    else
                        p.tasa_mayor_anterior 
                        * 0.01
                        * (p.avaluo_total_anterior * e.factor_actualizacion - p.avaluo_exento_anterior_ajustado)
                    end
                    * 0.5, -- cuota semestral
           p.cuota_sin_benef_alza_gradual =
               case when cod_destino = 'H' then
                        p.tasa_menor 
                        * 0.01
                        * greatest(0, least(p.avaluo_total, s.avaluo_cambio_tasa) - p.avaluo_exento)
                      + p.tasa_mayor 
                        * 0.01
                        * greatest(0, p.avaluo_total - greatest(s.avaluo_cambio_tasa, p.avaluo_exento))
                    else
                        p.tasa_mayor * 0.01 * (p.avaluo_total - p.avaluo_exento)
                    end
                    * 0.5 -- cuota semestral
     where p.id_simulacion = p_id_simulacion
       and p.rol = p_rol
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.update 1/3 finalizado');
    commit;

    -- se calcula cuota base = max(cuota_comparacion, cuota_base_minima)
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
       set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima)
     where p.id_simulacion = p_id_simulacion
       and p.rol = p_rol
       and p.tipo not in ('BC', 'PA');
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.update 2/3 finalizado');
    commit;

    -- se determina si predio tiene sobretasa
    update sim_predio p
       set p.hay_sobretasa = null
     where p.id_simulacion = p_id_simulacion
       and p.rol = p_rol;
    update sim_predio p
      join brtmpnosne s
            on s.id_simulacion = p_id_simulacion
           and s.rol = p.rol 
      left join brsimsobretasa n
            on n.id_simulacion = p_id_simulacion
           and n.rol = p.rol 
       set p.hay_sobretasa = 1
     where p.id_simulacion = p_id_simulacion
       and p.rol = p_rol
       and n.id_simulacion is null
       and coalesce(p.anulacion_sobretasa, '_') not in ('T', 'U')
       and not (coalesce(p.tipo_abandono, '_') in ('F', 'S') and 
                p.fin_sobretasa >= 20221 /* por ahora en duro el ano, TODO: generalizar! */);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.update 3/3 finalizado');
    commit;

    -- se obtiene maximo incremento de cuota anual
    select coalesce(max_incremento_cuota_anual, 0.1)
      into l_max_incremento_cuota_anual
      from simulacion s
     where s.id = p_id_simulacion;

    delete from sim_contribuciones2
     where id_simulacion = p_id_simulacion
       and rol = p_rol;

    insert into sim_contribuciones2(
           id_simulacion,
           rol,
           cont_sin_benef_alza_gradual,
           cont_adicional,
           cont_sobretasa,
           cont_neta_bam,
           cont_adicional_bam,
           cont_sobretasa_bam,
           cont_neta_1,
           cont_neta_2
           )
    select p.id_simulacion,
           p.rol,
           p.cuota_sin_benef_alza_gradual,
           coalesce(s.factor_contribucion_adicional, 0.00025)
               * 0.5                -- cuota semestral
               * case when p.cod_destino = 'H' then
                     greatest(0, p.avaluo_total - greatest(p.avaluo_exento, s.avaluo_cambio_tasa))
                 else
                     p.avaluo_total - p.avaluo_exento
                 end,
           case when sp.rol is null then 0 else p.cuota_sin_benef_alza_gradual end,
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa,
           least(p.cuota_sin_benef_alza_gradual, p.cuota_base * (1 + coalesce(s.max_incremento_cuota_1, 0.25))),
           least(
               least(p.cuota_sin_benef_alza_gradual, 
                     p.cuota_base * (1 + coalesce(s.max_incremento_cuota_1, 0.25))) 
               * (1 + l_max_incremento_cuota_anual), 
               p.cuota_sin_benef_alza_gradual)
      from sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac e 
            on e.eac = s.eac
      left join sobretasa_predio sp
            on sp.id_simulacion = p_id_simulacion
           and sp.rol = p.rol
      left join beneficio_adulto_mayor bam
            on bam.id_simulacion = p_id_simulacion
           and bam.rol = p.rol
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.insert finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2() finalizado');
    commit;
end;
//

delimiter ;

/*
prueba:
    call calcula_contribuciones('14', 0);
*/
