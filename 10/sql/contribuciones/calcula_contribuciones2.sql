delimiter ;
drop function if exists cuota_comparacion;
drop procedure if exists calcula_contribuciones2;
drop procedure if exists calcula_contribuciones2_rol;
drop procedure if exists calcula_copia_contribuciones2;
drop procedure if exists recalcula_contribuciones2;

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
    
    -- eac                | tasa menor | tasa mayor | cambio tasa | exencion habitacional | exencion pleno derecho
    --  11                |      0.933 |      1.088 |             |            36.845.717 |                199.931
    --  12 (eriazo - sne) |          X |      1.131 |                                    
    --  14                |      0.933 |      1.088 | 131.591.830 |            47.360.490 |                199.931

    declare l_cuota int;
    declare l_max_incremento_cuota_anual decimal(5,3);

    -- TODO: falta calcular/registrar cont_cuota1_concepto, cont_cuota2_concepto
    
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
                        * greatest(0, least(p.avaluo_total_anterior * e.factor_actualizacion, 
                                            s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion)
                                      -- TODO: el avaluo exento anterior debe multiplicarse por s.ipc_desde_creacion 
                                      --       cuando el tipo de avaluo exento es 3, y por e.factor_actualizacion
                                      --       en caso contrario; por ahora usamos p.avaluo_exento_anterior_externo,
                                      --       cargado desde BRMAECONTOT.txt
                                      -- - p.avaluo_exento_anterior * e.factor_actualizacion
                                      - coalesce(p.avaluo_exento_anterior_externo, 0) -- por ahora, cargado desde BRMAECONTOT.txt
                                  )
                      + p.tasa_mayor_anterior 
                        * greatest(0, p.avaluo_total_anterior * e.factor_actualizacion
                                      - greatest(s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion, 
                                      -- TODO: el avaluo exento anterior debe multiplicarse por s.ipc_desde_creacion 
                                      --       cuando el tipo de avaluo exento es 3, y por e.factor_actualizacion
                                      --       en caso contrario; por ahora usamos p.avaluo_exento_anterior_externo,
                                      --       cargado desde BRMAECONTOT.txt
                                                 -- p.avaluo_exento_anterior * e.factor_actualizacion)
                                                 coalesce(p.avaluo_exento_anterior_externo, 0)) -- por ahora, cargado desde BRMAECONTOT.txt
                                  )
                    else
                        p.tasa_mayor_anterior 
                        -- * (p.avaluo_total_anterior - p.avaluo_exento_anterior) 
                        -- * e.factor_actualizacion
                        * (p.avaluo_total_anterior * e.factor_actualizacion - coalesce(p.avaluo_exento_anterior_externo, 0))
                    end
                    * 0.01 -- tasas son porcentajes
                    * 0.5, -- cuota semestral

               /* creo que esto seria lo logico 
               case when cod_destino = 'H' then
                        p.tasa_menor_anterior
                        * greatest(0, least(p.avaluo_total_anterior, s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion)
                                       - p.avaluo_exento_anterior
                                  )
                      + p.tasa_mayor_anterior 
                        * greatest(0, p.avaluo_total_anterior
                                      - greatest(s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion, p.avaluo_exento_anterior)
                                  )
                    else
                        p.tasa_mayor_anterior 
                        * (p.avaluo_total_anterior - p.avaluo_exento_anterior)
                    end
                    * e.factor_actualizacion
                    * 0.01
                    * 0.5, -- cuota semestral
               */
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
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.update 1/3 finalizado');
    commit;

    -- se calcula cuota base = max(cuota_comparacion, cuota_base_minima)
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
       set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima * s.ipc_desde_creacion)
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
           cnt_pre_cuota_compara,
           cnt_pre_cbase,
           cont_sin_benef_alza_gradual,
           cont_adicional,
           hay_sobretasa,
           cont_neta_bam,
           cont_adicional_bam,
           cont_sobretasa_bam
           )
    select p.id_simulacion,
           p.rol,
           p.cuota_comparacion,
           p.cuota_base,
           p.cuota_sin_benef_alza_gradual,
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
            on bam.id_simulacion = p_id_simulacion
           and bam.rol = p.rol_actual
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA');
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.insert finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure recalcula_contribuciones2(
    p_id_simulacion int
) modifies sql data
begin
    update sim_predio
       set cuota_comparacion = null,
           cuota_sin_benef_alza_gradual = null,
           cuota_base = null,
           hay_sobretasa = null
     where id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'recalcula_contribuciones2.update (reset) finalizado');
    commit;

    delete from sim_contribuciones2
     where id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'recalcula_contribuciones2.delete (reset) finalizado');
    commit;
    
    call calcula_contribuciones2(p_id_simulacion);
end;
//

create 
-- definer = jnavarro 
procedure calcula_copia_contribuciones2(
    p_simulacion int
) modifies sql data
begin
    declare l_id_simulacion int;
    declare l_id_simulacion_a int;
    declare l_id_simulacion_i int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    select s.id
      into l_id_simulacion_a
      from simulacion s
     where s.simulacion = p_simulacion
       and s.origen = 'A';

    select s.id
      into l_id_simulacion_i
      from simulacion s
     where s.simulacion = p_simulacion
       and s.origen = 'I';

    -- se agrega registro correspondiente a simulacion
    insert into simulacion(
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
    select eac,
           'Cont1',
           simulacion,
           tipo,
           0,
           'copia para evaluacion de contribuciones',
           now(),
           sysdate(), -- revisar esto!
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
      from simulacion
     where id = l_id_simulacion_i;

    -- se obtiene id simulacion insertada
    set l_id_simulacion = last_insert_id();

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into sim_predio(
            id_simulacion,
            rol,
            eac_base,
            tipo,
            tiene_bien_comun,
            cod_comuna,
            manzana,
            num_predio,
            rol_actual,
            cod_comuna_actual,
            manzana_actual,
            num_predio_actual,
            cod_destino,
            cod_ubicacion,
            superficie,
            ano_vigencia_desde,
            ano_vigencia_hasta,
            piso_maximo,
            cod_exencion1,
            ano_exencion1,
            factor_exencion1,
            cod_exencion2,
            ano_exencion2,
            factor_exencion2,
            cod_exencion_particular,
            factor_exencion_particular,
            tasa_menor_anterior,
            tasa_mayor_anterior,
            tasa_menor,
            tasa_mayor,
            cod_ah,
            avaluo_total_anterior,
            avaluo_exento_anterior,
            avaluo_lineas_terreno,
            avaluo_lineas_construccion,
            avaluo_global,
            factor_avaluo_global,
            avaluo_total_externo,
            avaluo_exento_externo,
            hay_reavaluo,
            anulacion_sobretasa,
            tipo_abandono,
            inicio_sobretasa,
            fin_sobretasa)
        select
            l_id_simulacion,
            a.rol,
            a.eac_base,
            a.tipo,
            a.tiene_bien_comun,
            a.cod_comuna,
            a.manzana,
            a.num_predio,
            a.rol_actual,
            a.cod_comuna_actual,
            a.manzana_actual,
            a.num_predio_actual,
            a.cod_destino,
            a.cod_ubicacion,
            a.superficie,
            a.ano_vigencia_desde,
            a.ano_vigencia_hasta,
            a.piso_maximo,
            a.cod_exencion1,
            a.ano_exencion1,
            a.factor_exencion1,
            a.cod_exencion2,
            a.ano_exencion2,
            a.factor_exencion2,
            a.cod_exencion_particular,
            a.factor_exencion_particular,
            a.tasa_menor_anterior,
            a.tasa_mayor_anterior,
            a.tasa_menor,
            a.tasa_mayor,
            a.cod_ah,
            a.avaluo_total_anterior,
            a.avaluo_exento_anterior,
            a.avaluo_lineas_terreno,
            a.avaluo_lineas_construccion,
            a.avaluo_global,
            a.factor_avaluo_global,
            i.avaluo_total,
            i.avaluo_exento,
            a.hay_reavaluo,
            a.anulacion_sobretasa,
            a.tipo_abandono,
            a.inicio_sobretasa,
            a.fin_sobretasa
          from sim_predio a
          join sim_predio i
                on i.id_simulacion = l_id_simulacion_i
               and i.rol = a.rol
         where a.id_simulacion = l_id_simulacion_a
           and a.cod_comuna = l_cod_comuna;

        insert into log(id_simulacion, texto) values(l_id_simulacion, concat('calcula_copia_contribuciones2() comuna ', l_cod_comuna, ' finalizado'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(l_id_simulacion, 'calcula_copia_contribuciones2() sim_predio inicializado');
    commit;    

    call calcula_contribuciones2(l_id_simulacion);

    insert into log(id_simulacion, texto) values(l_id_simulacion, 'calcula_copia_contribuciones2() finalizado');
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
                        * greatest(0, least(p.avaluo_total_anterior * e.factor_actualizacion, 
                                            s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion)
                                      - coalesce(p.avaluo_exento_anterior_externo, 0)
                                  )
                      + p.tasa_mayor_anterior 
                        * greatest(0, p.avaluo_total_anterior * e.factor_actualizacion
                                      - greatest(s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion, 
                                                 coalesce(p.avaluo_exento_anterior_externo, 0))
                                  )
                    else
                        p.tasa_mayor_anterior 
                        * (p.avaluo_total_anterior * e.factor_actualizacion - coalesce(p.avaluo_exento_anterior_externo, 0)) 
                    end
                    * 0.01 -- tasas son porcentajes
                    * 0.5, -- cuota semestral
           p.cuota_sin_benef_alza_gradual =
               case when cod_destino = 'H' then
                        p.tasa_menor 
                        * greatest(0, least(p.avaluo_total, s.avaluo_cambio_tasa) - p.avaluo_exento)
                      + p.tasa_mayor 
                        * greatest(0, p.avaluo_total - greatest(s.avaluo_cambio_tasa, p.avaluo_exento))
                    else
                        p.tasa_mayor * 0.01 * (p.avaluo_total - p.avaluo_exento)
                    end
                    * 0.01 -- tasas son porcentajes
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
       set p.cuota_base = greatest(p.cuota_comparacion, s.cuota_base_minima * s.ipc_desde_creacion)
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
       and p.rol = p_rol
       and p.tipo not in ('BC', 'PA');

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2.insert finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contribuciones2() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
function cuota_comparacion(
    p_id_simulacion int,
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_cuota_comparacion decimal(20,0);

    select case when p.tipo in ('BC', 'PA') then null
                when p.cod_destino = 'H' then
                    p.tasa_menor_anterior
                    * greatest(0, least(p.avaluo_total_anterior * e.factor_actualizacion, 
                                        s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion)
                                  - coalesce(p.avaluo_exento_anterior_externo, 0) -- por ahora, cargado desde BRMAECONTOT.txt
                              )
                  + p.tasa_mayor_anterior 
                    * greatest(0, p.avaluo_total_anterior * e.factor_actualizacion
                                  - greatest(s.avaluo_cambio_tasa_anterior * s.ipc_desde_creacion, 
                                             coalesce(p.avaluo_exento_anterior_externo, 0)) -- por ahora, cargado desde BRMAECONTOT.txt
                              )
                else
                    p.tasa_mayor_anterior 
                    * (p.avaluo_total_anterior * e.factor_actualizacion - coalesce(p.avaluo_exento_anterior_externo, 0))
                end
                * 0.01 -- tasas son porcentajes
                * 0.5  -- cuota semestral
      into l_cuota_comparacion
      from sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac_base e
            on e.eac = s.eac
           and e.eac_base = p.eac_base 
     where p.id_simulacion = p_id_simulacion
       and p.rol = p_rol;

    return l_cuota_comparacion;
end;
//

delimiter ;

/*
prueba:
    call calcula_contribuciones('14', 0);
*/
