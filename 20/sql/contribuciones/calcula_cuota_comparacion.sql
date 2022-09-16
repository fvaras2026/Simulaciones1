use avaluo20;

delimiter ;
drop function if exists cuota_comparacion;
drop procedure if exists calcula_cuota_comparacion;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_cuota_comparacion(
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

    declare l_calcula_avaluo_exento_habitacional int;

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion');

    -- TODO: falta calcular/registrar cont_cuota1_concepto, cont_cuota2_concepto

    -- TODO: ordenar! el ideal es actualizar vigente a moneda de EAC, y operar con moneda de EAC;
    --       luego, al pasar de tabla predio a contribucion se actualiza a moneda en curso (proceso.moneda)
    
    -- TODO: actualizar! (por ahora me preocupo de version que registra la cuota anterior)
    
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.avaluo_anterior_ajustado');

    update predio p
      join proceso s
            on s.id = p_id_proceso
      join eac
            on eac.eac = s.eac
      join eac eab
            on eab.eac = p.eac_base
      left join eac_tasa t
            on t.eac = p.eac_base
           and t.cod_comuna is null
           and t.cod_destino = 'H'
           and t.tasa = 0 
      left join cambio_moneda cab -- cambio moneda desde eac base a eac destino
            on cab.moneda1 = eab.moneda
           and cab.moneda2 = eac.moneda
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
       set avaluo_total_anterior_ajustado = p.avaluo_total_anterior 
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1),
           avaluo_exento_anterior_ajustado = 
               -- la multiplicacion por factor actualizacion puede factorizarse,
               -- extrayendose fuera del case, revisar esto cuando se haya clarificado
               -- la logica para destino habitacional
               case when coalesce(s.calcula_avaluo_exento_habitacional, 0) = 1
                          and p.tipo_avaluo_exento_anterior = 'HBTCN' 
                          and p.avaluo_total_anterior > t.hasta_avaluo
                         -- 2022/09/07: por ahora usamos factor actualizacion,
                         --             TODO: revisar esto en proximo reavaluo habitacional,
                         --                   al parecer la documentacion indica estas diferencias!
                         -- then p.avaluo_exento_anterior_calc * s.ipc_desde_creacion
                         then p.avaluo_exento_anterior_calc
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1)
                    when coalesce(s.calcula_avaluo_exento_habitacional, 0) = 1
                          and p.tipo_avaluo_exento_anterior = 'HBTCN' 
                         then p.avaluo_total_anterior
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1)
                    else p.avaluo_exento_anterior_calc
                                          * coalesce(cab.factor_actualizacion, 1)
                                          * coalesce(cam.factor_actualizacion, 1)
               end
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA');
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.avaluo_anterior_ajustado');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_comparacion, general');

    -- cuota comparacion para destino general
    update predio pr
      join (
    select p.rol,
           round(sum(t.tasa * (least(p.avaluo_total_anterior_ajustado, 
                                     -- coalesce(round(t.hasta_avaluo * s.ipc_desde_creacion), 
                                     coalesce(round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                              p.avaluo_total_anterior_ajustado)) 
                               -- - greatest(round(t.desde_avaluo * s.ipc_desde_creacion), 
                               - greatest(round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                          coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado)))
                )) cuota_comparacion
      from predio p
      join proceso s
            on s.id = p.id_proceso
      join eac
            on eac.eac = s.eac
      join eac_tasa t
            on t.eac = p.eac_base
           and t.cod_comuna is null
           and t.cod_destino is null
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA')
       -- and round(t.desde_avaluo * s.ipc_desde_creacion) < p.avaluo_total_anterior_ajustado
       and round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)) < p.avaluo_total_anterior_ajustado
       and (t.hasta_avaluo is null
            -- or round(t.hasta_avaluo * s.ipc_desde_creacion) 
            or round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)) 
               > coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado))
     group by p.rol) a
            on a.rol = pr.rol
       set pr.cuota_comparacion = coalesce(a.cuota_comparacion, 0)
                                * 0.01 -- tasas son porcentajes
                                * 0.5  -- cuota semestral
     where pr.id_proceso = p_id_proceso
       and pr.cod_comuna = p_cod_comuna
       and pr.tipo not in ('BC', 'PA');

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_comparacion, general');

    -- cuota comparacion para destino particular (habitacional)
    -- por ahora solo consideramos esto si se procesa destino habitacional,
    -- dado que hay casos de predios con destino habitacional en reavaluo SNE
    select calcula_avaluo_exento_habitacional
      into l_calcula_avaluo_exento_habitacional
      from proceso
     where id = p_id_proceso;
    
    if l_calcula_avaluo_exento_habitacional = 1 then

        call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_comparacion, particular');

        update predio pr
          join (
        select p.rol,
               round(sum(t.tasa * (least(p.avaluo_total_anterior_ajustado, 
                                         -- coalesce(round(t.hasta_avaluo * s.ipc_desde_creacion), 
                                         coalesce(round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                                  p.avaluo_total_anterior_ajustado)) 
                                   -- - greatest(round(t.desde_avaluo * s.ipc_desde_creacion), 
                                   - greatest(round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                              coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado)))
                    )) contrib
          from predio p
          join proceso s
                on s.id = p.id_proceso
          join eac
                on eac.eac = s.eac
          join eac_tasa t
                on t.eac = p.eac_base
               and t.cod_comuna is null
               and t.cod_destino = p.cod_destino
          left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
                on cam.moneda1 = eac.moneda
               and cam.moneda2 = s.moneda
         where p.id_proceso = p_id_proceso
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
           -- and round(t.desde_avaluo * s.ipc_desde_creacion) < p.avaluo_total_anterior_ajustado
           and round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)) < p.avaluo_total_anterior_ajustado
           and (t.hasta_avaluo is null
                -- or round(t.hasta_avaluo * s.ipc_desde_creacion) 
                or round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)) 
                   > coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado))
         group by p.rol) a
                on a.rol = pr.rol
           set pr.cuota_comparacion = coalesce(a.contrib, 0)
                                    * 0.01 -- tasas son porcentajes
                                    * 0.5  -- cuota semestral
         where pr.id_proceso = p_id_proceso
           and pr.cod_comuna = p_cod_comuna
           and pr.tipo not in ('BC', 'PA');

        call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_comparacion, particular');
    end if;

    /*
    -- se calcula cuota de comparacion (inicial) y cuota sin beneficio alza gradual (tope)
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_comparacion');

    update predio p
      join proceso s
            on s.id = p_id_proceso
       set p.cuota_comparacion = 
               case when cod_destino = 'H' then
                        p.tasa_menor_anterior
                        * greatest(0, least(p.avaluo_total_anterior_ajustado,
                                            s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion)
                                      - coalesce(p.avaluo_exento_anterior_ext, 
                                                 p.avaluo_exento_anterior_ajustado)
                                  )
                      + p.tasa_mayor_anterior 
                        * greatest(0, p.avaluo_total_anterior_ajustado
                                      - greatest(s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion, 
                                                 coalesce(p.avaluo_exento_anterior_ext, 
                                                          p.avaluo_exento_anterior_ajustado))
                                  )
                    else
                        p.tasa_mayor_anterior 
                        * (p.avaluo_total_anterior_ajustado
                           - coalesce(p.avaluo_exento_anterior_ext,
                                      p.avaluo_exento_anterior_ajustado))
                    end
                    * 0.01 -- tasas son porcentajes
                    * 0.5, -- cuota semestral

               -- creo que esto seria lo logico 
               -- case when cod_destino = 'H' then
               --          p.tasa_menor_anterior
               --          * greatest(0, least(p.avaluo_total_anterior, s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion)
               --                         - p.avaluo_exento_anterior
               --                    )
               --        + p.tasa_mayor_anterior 
               --          * greatest(0, p.avaluo_total_anterior
               --                        - greatest(s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion, p.avaluo_exento_anterior)
               --                    )
               --      else
               --          p.tasa_mayor_anterior 
               --          * (p.avaluo_total_anterior - p.avaluo_exento_anterior)
               --      end
               --      * e.factor_actualizacion
               --      * 0.01
               --      * 0.5, -- cuota semestral
           p.cuota_sin_benef_alza_gradual =
               case when cod_destino = 'H' then
                        p.tasa_menor 
                        * greatest(0, least(p.avaluo_total, s.avaluo_cambio_tasa) - p.avaluo_exento)
                      + p.tasa_mayor 
                        * greatest(0, p.avaluo_total - greatest(s.avaluo_cambio_tasa, p.avaluo_exento))
                    else
                        p.tasa_mayor * (p.avaluo_total - p.avaluo_exento)
                    end
                    * 0.01 -- tasas son porcentajes
                    * 0.5  -- cuota semestral
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA');

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_comparacion');
    */
    
    -- se calcula cuota base = max(cuota_comparacion, cuota_base_minima)

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_base');

    update predio p
      join proceso s
            on s.id = p_id_proceso
      join eac
            on eac.eac = s.eac
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
       -- set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima * s.ipc_desde_creacion)
       set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima * coalesce(cam.factor_actualizacion, 1))
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA');
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion, update predio.cuota_base');
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_comparacion');
end;
//

create 
-- definer = jnavarro 
function cuota_comparacion(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_cuota_comparacion decimal(20,0);

    -- calculo para comuna exenta
    select t.tasa
      into l_cuota_comparacion
      from predio p
      join proceso s
            on s.id = p.id_proceso
      left join eac_tasa t
            on t.eac = p.eac_base
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino is null
           and t.desde_avaluo = 0
           and t.hasta_avaluo is null
           and t.tasa = 0
     where p.id_proceso = p_id_proceso
       and p.rol = p_rol;

	if l_cuota_comparacion is not null then
        return l_cuota_comparacion;
    end if;

    -- calculo para destino
    select round(sum(t.tasa * (least(p.avaluo_total_anterior_ajustado, 
                                     -- coalesce(round(t.hasta_avaluo * s.ipc_desde_creacion), 
                                     coalesce(round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                              p.avaluo_total_anterior_ajustado)) 
                               -- - greatest(round(t.desde_avaluo * s.ipc_desde_creacion), 
                               - greatest(round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                          coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado)))
                    )
                    * 0.01 -- tasas son porcentajes
                    * 0.5  -- cuota semestral
                ) 
      into l_cuota_comparacion
      from predio p
      join proceso s
            on s.id = p.id_proceso
      join eac
            on eac.eac = s.eac
      left join eac_tasa t
            on t.eac = p.eac_base
           and t.cod_comuna is null
           and t.cod_destino = p.cod_destino
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
     where p.id_proceso = p_id_proceso
       and p.rol = p_rol
       -- and round(t.desde_avaluo * s.ipc_desde_creacion) < p.avaluo_total_anterior_ajustado
       and round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)) < p.avaluo_total_anterior_ajustado
       and (t.hasta_avaluo is null
            -- or round(t.hasta_avaluo * s.ipc_desde_creacion) 
            or round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)) 
               > coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado));

	if l_cuota_comparacion is not null then
        return l_cuota_comparacion;
    end if;

    -- calculo general
    select round(sum(t.tasa * (least(p.avaluo_total_anterior_ajustado, 
                                     -- coalesce(round(t.hasta_avaluo * s.ipc_desde_creacion), 
                                     coalesce(round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                              p.avaluo_total_anterior_ajustado)) 
                               -- - greatest(round(t.desde_avaluo * s.ipc_desde_creacion), 
                               - greatest(round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)), 
                                          coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado)))
                    )
                    * 0.01 -- tasas son porcentajes
                    * 0.5  -- cuota semestral
                ) 
      into l_cuota_comparacion
      from predio p
      join proceso s
            on s.id = p.id_proceso
      join eac
            on eac.eac = s.eac
      left join eac_tasa t
            on t.eac = p.eac_base
           and t.cod_comuna is null
           and t.cod_destino is null
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = eac.moneda
           and cam.moneda2 = s.moneda
     where p.id_proceso = p_id_proceso
       and p.rol = p_rol
       -- and round(t.desde_avaluo * s.ipc_desde_creacion) < p.avaluo_total_anterior_ajustado
       and round(t.desde_avaluo * coalesce(cam.factor_actualizacion, 1)) < p.avaluo_total_anterior_ajustado
       and (t.hasta_avaluo is null
            -- or round(t.hasta_avaluo * s.ipc_desde_creacion) 
            or round(t.hasta_avaluo * coalesce(cam.factor_actualizacion, 1)) 
               > coalesce(p.avaluo_exento_anterior_ext, p.avaluo_exento_anterior_ajustado));

    return l_cuota_comparacion;
end;
//

delimiter ;
