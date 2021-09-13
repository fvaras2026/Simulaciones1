delimiter ;
drop procedure if exists calcula_contribuciones;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_contribuciones(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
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

    /* tasa menor y mayor (anterior y simulacion) se crean en crea_simulacion
    -- se calcula tasa menor, tasa mayor (anterior y simulacion)
    update sim_predio p
      left join eac e 
            on e.eac = p.eac_base
      left join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
      left join tasa_comuna t 
            on t.eac = p_eac
           and t.simulacion = p_simulacion
           and t.cod_comuna = p.cod_comuna 
       set p.tasa_menor_anterior = case when cod_destino = 'H' then coalesce(t.tasa, e.tasa_menor)
                                                               else coalesce(t.tasa, e.tasa_mayor)
                                   end,
           p.tasa_mayor_anterior = coalesce(t.tasa, e.tasa_mayor),
           p.tasa_menor = case when cod_destino = 'H' then coalesce(t.tasa, s.tasa_menor)
                                                      else coalesce(t.tasa, s.tasa_mayor)
                          end,
           p.tasa_mayor = coalesce(t.tasa, s.tasa_mayor)
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    */

    -- TODO: corregir avaluo_exento_anterior_ajustado (por ahora, igual a avaluo_exento_anterior)
    update sim_predio
       set avaluo_exento_anterior_ajustado = avaluo_exento_anterior
     where avaluo_exento_anterior_ajustado is null;

    -- se calcula cuota de comparacion (inicial) y cuota sin beneficio alza gradual (tope)
    update sim_predio p
      join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
       set p.cuota_comparacion = 
               case when cod_destino = 'H' then
                        p.tasa_menor_anterior * greatest(0, least(p.avaluo_total_anterior, s.avaluo_cambio_tasa_anterior)
                                                            - p.avaluo_exento_anterior_ajustado
                                                        )
                      + p.tasa_mayor_anterior * greatest(0, p.avaluo_total_anterior 
                                                            - greatest(s.avaluo_cambio_tasa_anterior, p.avaluo_exento_anterior_ajustado)
                                                        )
                    else
                        p.tasa_mayor_anterior * p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado
                    end
                    * 0.5, -- cuota semestral
           p.cuota_sin_benef_alza_gradual =
               case when cod_destino = 'H' then
                        p.tasa_menor * greatest(0, least(p.avaluo_total, s.avaluo_cambio_tasa) - p.avaluo_exento)
                      + p.tasa_mayor * greatest(0, p.avaluo_total - greatest(s.avaluo_cambio_tasa, p.avaluo_exento))
                    else
                        p.tasa_mayor * p.avaluo_total - p.avaluo_exento
                    end
                    * 0.5 -- cuota semestral
     where p.eac = p_eac
       and p.simulacion = p_simulacion;

    -- se calcula cuota base = max(cuota_comparacion, cuota_base_minima)
    update sim_predio p
      join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
       set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima)
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- cuota 1
    insert into sim_contribucion(
           eac,
           simulacion,
           rol,
           ano_eac,
           cuota,
           -- ano,
           -- semestre,
           contribucion_sin_benef_alza_gradual,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa,
           contribucion_neta_bam,
           contribucion_adicional_bam,
           contribucion_sobretasa_bam
           )
    select p.eac,
           p.simulacion,
           p.rol,
           e.ano,
           1,
           -- e.ano,
           -- 1,
           p.cuota_sin_benef_alza_gradual,
           least(p.cuota_sin_benef_alza_gradual, p.cuota_base * (1 + s.max_incremento_cuota_1 /* 0.25 */)),
           s.contribucion_sobretasa -- 0.00025
               * 0.5              -- cuota semestral
               * case when p.cod_destino = 'H' then
                     greatest(0, p.avaluo_total - greatest(p.avaluo_exento, s.avaluo_cambio_tasa))
                 else
                     p.avaluo_total - p.avaluo_exento
                 end,
           case when sp.rol is null then 0 else p.cuota_sin_benef_alza_gradual end,
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa           
      from sim_predio p
      join eac e 
            on e.eac = p.eac
      join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
      left join sobretasa_predio sp
            on sp.eac = p_eac
           and sp.simulacion = p_simulacion
           and sp.rol = p.rol
      left join beneficio_adulto_mayor bam
            on bam.eac = p_eac
           and bam.simulacion = p_simulacion
           and bam.rol = p.rol -- TODO: revisar la logica de join, ver si puede aplicar a toda una manzana o comuna
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- se obtiene maximo incremento de cuota anual
    select coalesce(max_incremento_cuota_anual, 0.1)
      into l_max_incremento_cuota_anual
      from simulacion s
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    -- se calculan cuotas 2 a 8 (TODO: confirmar que beneficio de alza maxima = 1.1
    --                                 es solo para contribucion neta, y no aplica para
    --                                 adicional ni sobretasa)
    set l_cuota = 2;
    while l_cuota <= 8 do
        insert into sim_contribucion(
               eac,
               simulacion,
               rol,
               ano_eac,
               cuota,
               contribucion_sin_benef_alza_gradual,
               contribucion_neta,
               contribucion_adicional,
               contribucion_sobretasa,
               contribucion_neta_bam,
               contribucion_adicional_bam,
               contribucion_sobretasa_bam)
        select c.eac,
               c.simulacion,
               c.rol,
               c.ano_eac,
               l_cuota,
               c.contribucion_sin_benef_alza_gradual,
               least(c.contribucion_neta * (1 + l_max_incremento_cuota_anual), c.contribucion_sin_benef_alza_gradual), 
               c.contribucion_adicional,
               c.contribucion_sobretasa,
               c.contribucion_neta_bam,
               c.contribucion_adicional_bam,
               c.contribucion_sobretasa_bam
          from sim_contribucion c
         where c.eac = p_eac
           and c.simulacion = p_simulacion
           and c.cuota = l_cuota - 1;
        
        set l_cuota = l_cuota + 1;
    end while;
end;
//

delimiter ;

/*
prueba:
    call calcula_contribuciones('14', 0);
*/
