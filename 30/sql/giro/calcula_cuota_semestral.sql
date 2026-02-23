use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_cuota_semestral;
drop procedure if exists avaluo30.calcula_cuota_semestral_comuna;
drop procedure if exists avaluo30.calcula_cuota_semestral_pais;
drop procedure if exists avaluo30.calcula_cuota_semestral_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_cuota_semestral_pais(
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

    if tarea_cerrada(p_id_proceso, '0', 'calcula_cuota_semestral_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'calcula_cuota_semestral_pais');

    -- TODO: parametrizar valores 1.25, 1.1, 0.00025 en tabla av30_proceso.proceso

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_cuota_semestral_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'calcula_cuota_semestral_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuota_semestral_comuna(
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

    declare l_cuota int;
    declare l_incluye_sobretasa int;
    declare l_incluye_adicional_025 int;
    declare l_cambio_tasa_habitacional int;
    declare l_num_cuotas int;

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_cuota_semestral 1') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_semestral 1');

    select t.num_cuotas,
           t.incluye_sobretasa,
           t.incluye_adicional_025
      into l_num_cuotas,
           l_incluye_sobretasa,
           l_incluye_adicional_025
      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.tipo_serie t
            on t.codigo = e.serie
           and t.detalle = coalesce(e.detalle, '')
     where s.id = p_id_proceso;
    
    select coalesce(e.monto_cambio_tasa, 0)
      into l_cambio_tasa_habitacional
      from av30_simulacion.exenciones_y_tasas e 
     where e.id_proceso = p_id_proceso;

    /*
    insert into av30_simulacion.cuota_semestral(
           id_proceso,
           rol,
           es_futuro,
           ano_eac,
           cuota,
           sin_alza_gradual,
           neta_calc,
           adicional_calc,
           sobretasa_calc,
           neta_bam,
           adicional_bam,
           sobretasa_bam)
    select s.id,
           p.rol,
           p.es_futuro,
           e.ano,
           1,
           
           -- cuota sin alza gradual
           sag.cuota_semestral,
           
           -- contribucion neta calculada
           case when p.es_futuro = 1
                then sag.cuota_semestral
                else round(least(sag.cuota_semestral, 
                                 round(cb.cuota_base * (1 + e.max_incremento_cuota_1)),
                                 case when pp.es_simulacion0 = 1
                                      then round(coalesce(c.neta, 0) / coalesce(ipc.factor_actualizacion, 1)) 
                                      else 999999999999999999999 -- este operando solo aplica para sim0
                                 end
                                ))
           end,
           
           -- contribucion adicional calculada
           case when l_incluye_adicional_025 = 0
               then 0
               else
                   round(
                       round(
                            0.00025               -- factor contribucion adicional
                            * greatest(
                                sag.avaluo 
                                - greatest(
                                    sag.avaluo_exento, 
                                    case when pc.cod_destino = 'H'
                                        then l_cambio_tasa_habitacional
                                        else 0
                                    end
                                  ),
                                0                 -- por si avaluo < monto cambio tasa
                              )
                            / 2)                  -- obtiene cuota semestral
                       / 2) * 2                   -- redondea a par superior
               end,

           -- sobretasa calculada
           case when sne.id_param is not null -- sobretasa solo para SNE (TODO: confirmar!)
                 -- la siguiente condicion cambia por la linea siguiente, se simplifica
                 -- and n.id_param is null       -- no excluido de sobretasa
                 and sne.tiene_sobretasa = 1     -- no excluido de sobretasa
                 and coalesce(p.cod_ubicacion, pc.cod_ubicacion) = 'U'
                 and not ((coalesce(pc.anulacion_sobretasa, '_') like '%T%' or
                           coalesce(pc.anulacion_sobretasa, '_') like '%U%'
                          ) 
                          and (p.tipo = 'BC' or coalesce(pc.tiene_bien_comun, 0) = 1)
                         ) 

                 -- comentado el 17/07/2025:
                 -- TODO: revisar si se debe reponer el siguiente parrafo,
                 --       se elimino para habilitar la sobretasa en sim 0 
                 -- and not ((coalesce(pc.tipo_abandono, '_') like '%F%' or
                 --           coalesce(pc.tipo_abandono, '_') like '%S%'
                 --          ) 
                 --          and (coalesce(pc.fin_periodo, 0) = 0 or pc.fin_periodo >= e.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
                 --         )

                 and l_incluye_sobretasa = 1
                 -- en sim 0, consideramos sobretasa si es que en cuota vigente hay sobretasa
                 -- (dado que no contamos con lista de predios excluidos de sobretasa)
                 and (pp.es_simulacion0 = 0 or c.sobretasa > 0)
               then sag.cuota_semestral
               else 0
           end,

           -- beneficio adulto mayor
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa

      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pc
            on pc.id_catastro = s.id_catastro
           and pc.cod_comuna = p_cod_comuna
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0 then s.eac else pc.eac_base end
      join av30_simulacion.predio p
            on p.id_proceso = s.id_avaluo
           and p.rol = pc.rol 
      join av30_simulacion.cuota_base cb
            on cb.id_proceso = s.id
           and cb.rol = p.rol 
      join av30_simulacion.cuota_sag sag
            on sag.id_proceso = s.id
           and sag.rol = p.rol 
      left join av30_param_giro.bam bam
            on bam.id_param = s.id_param_bam
           and bam.rol = pc.rol
           -- 14/01/2026: se elimina la siguiente condicion desde EAC 2026
           and (pc.cod_destino = 'H' -- BAM solo aplica a predios habitacionales
                or e.ano >= 2026)
      left join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
           and sne.rol = p.rol 
      -- la aplicacion de sobretasa se integra en av30_param_predio.sne (columna tiene_sobretasa),
      -- por simplicidad
      -- left join av30_param_giro.sin_sobretasa n
      --       on n.id_param = s.id_param_sin_sobretasa
      --      and n.rol = pc.rol
      left join av30_catastro.catastro_cuota cc 
            on pp.es_simulacion0 = 1
           and cc.id_catastro = s.id_catastro
           and cc.activo = 1
      left join av30_catastro.cuota c 
            on pp.es_simulacion0 = 1
           and c.id_catastro_cuota = cc.id
           and c.rol = p.rol
           and c.num_cuota = 1 
      left join av30_general.cambio_moneda ipc 
            on pp.es_simulacion0 = 1
           and ipc.moneda1 = e.moneda
           and ipc.moneda2 = cc.moneda

     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_semestral 1');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_semestral 1, elimina valor 0');

    delete from av30_simulacion.cuota_semestral
     where id_proceso = p_id_proceso
       and total = 0;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_semestral 1, elimina valor 0');
    */

    insert into av30_simulacion.cuota_semestral(
           id_proceso,
           rol,
           es_futuro,
           ano_eac,
           cuota,
           sin_alza_gradual,
           neta_calc,
           adicional_calc,
           sobretasa_calc,
           neta_bam,
           adicional_bam,
           sobretasa_bam)
    select t.id,
           t.rol,
           t.es_futuro,
           t.ano_eac,
           1, -- cuota
           t.sin_alza_gradual,
           t.neta_calc,
           t.adicional_calc,
           t.sobretasa_calc,
           t.neta_bam,
           t.adicional_bam,
           t.sobretasa_bam
      from (
    select s.id,
           p.rol,
           p.es_futuro,
           e.ano ano_eac,

           -- cuota sin alza gradual
           sag.cuota_semestral sin_alza_gradual,
           
           -- contribucion neta calculada
           case when p.es_futuro = 1
                then sag.cuota_semestral
                else round(least(sag.cuota_semestral, 
                                 round(cb.cuota_base * (1 + e.max_incremento_cuota_1)),
                                 case when pp.es_simulacion0 = 1
                                      then round(coalesce(c.neta, 0) / coalesce(ipc.factor_actualizacion, 1)) 
                                      else 999999999999999999999 -- este operando solo aplica para sim0
                                 end
                                ))
           end neta_calc,
           
           -- contribucion adicional calculada
           case when l_incluye_adicional_025 = 0
               then 0
               else
                   round(
                       round(
                            0.00025               -- factor contribucion adicional
                            * greatest(
                                sag.avaluo 
                                - greatest(
                                    sag.avaluo_exento, 
                                    case when pc.cod_destino = 'H'
                                        then l_cambio_tasa_habitacional
                                        else 0
                                    end
                                  ),
                                0                 -- por si avaluo < monto cambio tasa
                              )
                            / 2)                  -- obtiene cuota semestral
                       / 2) * 2                   -- redondea a par superior
           end adicional_calc,

           -- sobretasa calculada
           case when sne.id_param is not null -- sobretasa solo para SNE (TODO: confirmar!)
                 -- la siguiente condicion cambia por la linea siguiente, se simplifica
                 -- and n.id_param is null       -- no excluido de sobretasa
                 and sne.tiene_sobretasa = 1     -- no excluido de sobretasa
                 and coalesce(p.cod_ubicacion, pc.cod_ubicacion) = 'U'
                 and not ((coalesce(pc.anulacion_sobretasa, '_') like '%T%' or
                           coalesce(pc.anulacion_sobretasa, '_') like '%U%'
                          ) 
                          and (p.tipo = 'BC' or coalesce(pc.tiene_bien_comun, 0) = 1)
                         ) 

                 -- comentado el 17/07/2025:
                 -- TODO: revisar si se debe reponer el siguiente parrafo,
                 --       se elimino para habilitar la sobretasa en sim 0 
                 -- and not ((coalesce(pc.tipo_abandono, '_') like '%F%' or
                 --           coalesce(pc.tipo_abandono, '_') like '%S%'
                 --          ) 
                 --          and (coalesce(pc.fin_periodo, 0) = 0 or pc.fin_periodo >= e.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
                 --         )

                 and l_incluye_sobretasa = 1
                 -- en sim 0, consideramos sobretasa si es que en cuota vigente hay sobretasa
                 -- (dado que no contamos con lista de predios excluidos de sobretasa)
                 and (pp.es_simulacion0 = 0 or c.sobretasa > 0)
               then sag.cuota_semestral
               else 0
           end sobretasa_calc,

           -- beneficio adulto mayor
           bam.contribucion_neta neta_bam,
           bam.contribucion_adicional adicional_bam,
           bam.contribucion_sobretasa sobretasa_bam,

           -- tiene_bam
           case when bam.contribucion_neta is null 
                 and bam.contribucion_adicional is null 
                 and bam.contribucion_sobretasa is null 
                then 0 
                else 1 
           end as tiene_bam,
           coalesce(bam.contribucion_neta, 0)
           + coalesce(bam.contribucion_adicional, 0)
           + coalesce(bam.contribucion_sobretasa, 0) as cuota_bam

      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pc
            on pc.id_catastro = s.id_catastro
           and pc.cod_comuna = p_cod_comuna
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0 then s.eac else pc.eac_base end
      join av30_simulacion.predio p
            on p.id_proceso = s.id_avaluo
           and p.rol = pc.rol 
      join av30_simulacion.cuota_base cb
            on cb.id_proceso = s.id
           and cb.rol = p.rol 
      join av30_simulacion.cuota_sag sag
            on sag.id_proceso = s.id
           and sag.rol = p.rol 
      left join av30_param_giro.bam bam
            on bam.id_param = s.id_param_bam
           and bam.rol = pc.rol
           -- 14/01/2026: se elimina la siguiente condicion desde EAC 2026
           and (pc.cod_destino = 'H' -- BAM solo aplica a predios habitacionales
                or e.ano >= 2026)
      left join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
           and sne.rol = p.rol 
      -- la aplicacion de sobretasa se integra en av30_param_predio.sne (columna tiene_sobretasa),
      -- por simplicidad
      -- left join av30_param_giro.sin_sobretasa n
      --       on n.id_param = s.id_param_sin_sobretasa
      --      and n.rol = pc.rol
      left join av30_catastro.catastro_cuota cc 
            on pp.es_simulacion0 = 1
           and cc.id_catastro = s.id_catastro
           and cc.activo = 1
      left join av30_catastro.cuota c 
            on pp.es_simulacion0 = 1
           and c.id_catastro_cuota = cc.id
           and c.rol = p.rol
           and c.num_cuota = 1 
      left join av30_general.cambio_moneda ipc 
            on pp.es_simulacion0 = 1
           and ipc.moneda1 = e.moneda
           and ipc.moneda2 = cc.moneda

     where s.id = p_id_proceso) t
     where t.neta_calc + t.adicional_calc + t.sobretasa_calc > 0
       and (t.tiene_bam = 0 or t.cuota_bam > 0);


    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_cuota_semestral 1');

    set l_cuota = 2;
    while l_cuota <= l_num_cuotas do
        call inicia_tarea(p_id_proceso, p_cod_comuna, concat('calcula_cuota_semestral ', l_cuota));
        insert into av30_simulacion.cuota_semestral (
               id_proceso,
               rol,
               es_futuro,
               ano_eac,
               cuota,
               sin_alza_gradual,
               neta_calc,
               adicional_calc,
               sobretasa_calc)
        select c.id_proceso,
               c.rol,
               c.es_futuro,
               c.ano_eac,
               c.cuota + 1,
               c.sin_alza_gradual,
               -- round(least(round(c.neta_calc * 1.1), c.sin_alza_gradual) / 2) * 2, 
               round(least(round(c.neta_calc * (1 + e.max_incremento_cuota_n)), c.sin_alza_gradual) / 2) * 2, 
               c.adicional_calc,
               c.sobretasa_calc
          from av30_proceso.proceso s
          join av30_proceso.eac e
                on e.eac = s.eac
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = p_cod_comuna
          join av30_simulacion.cuota_semestral c
                on c.id_proceso = s.id
               and c.rol = p.rol
               and c.cuota = l_cuota - 1
         where s.id = p_id_proceso;
        call cierra_tarea(p_id_proceso, p_cod_comuna, concat('calcula_cuota_semestral ', l_cuota));

        set l_cuota = l_cuota + 1;
    end while;
end;
//

create 
-- definer = jnavarro 
procedure calcula_cuota_semestral_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_cuota int;
    declare l_incluye_sobretasa int;
    declare l_incluye_adicional_025 int;
    declare l_cambio_tasa_habitacional int;
    declare l_num_cuotas int;

    select t.num_cuotas,
           t.incluye_sobretasa,
           t.incluye_adicional_025
      into l_num_cuotas,
           l_incluye_sobretasa,
           l_incluye_adicional_025
      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.tipo_serie t
            on t.codigo = e.serie
           and t.detalle = coalesce(e.detalle, '')
     where s.id = p_id_proceso;
    
    select coalesce(e.monto_cambio_tasa, 0)
      into l_cambio_tasa_habitacional
      from av30_simulacion.exenciones_y_tasas e 
     where e.id_proceso = p_id_proceso;

    insert into av30_simulacion.cuota_semestral(
           id_proceso,
           rol,
           es_futuro,
           ano_eac,
           cuota,
           sin_alza_gradual,
           neta_calc,
           adicional_calc,
           sobretasa_calc,
           neta_bam,
           adicional_bam,
           sobretasa_bam)
    select t.id,
           t.rol,
           t.es_futuro,
           t.ano_eac,
           1, -- cuota
           t.sin_alza_gradual,
           t.neta_calc,
           t.adicional_calc,
           t.sobretasa_calc,
           t.neta_bam,
           t.adicional_bam,
           t.sobretasa_bam
      from (
    select s.id,
           p.rol,
           p.es_futuro,
           e.ano ano_eac,

           -- cuota sin alza gradual
           sag.cuota_semestral sin_alza_gradual,
           
           -- contribucion neta calculada
           case when p.es_futuro = 1
                then sag.cuota_semestral
                else round(least(sag.cuota_semestral, 
                                 round(cb.cuota_base * (1 + e.max_incremento_cuota_1)),
                                 case when pp.es_simulacion0 = 1
                                      then round(coalesce(c.neta, 0) / coalesce(ipc.factor_actualizacion, 1)) 
                                      else 999999999999999999999 -- este operando solo aplica para sim0
                                 end
                                ))
           end neta_calc,
           
           -- contribucion adicional calculada
           case when l_incluye_adicional_025 = 0
               then 0
               else
                   round(
                       round(
                            0.00025               -- factor contribucion adicional
                            * greatest(
                                sag.avaluo 
                                - greatest(
                                    sag.avaluo_exento, 
                                    case when pc.cod_destino = 'H'
                                        then l_cambio_tasa_habitacional
                                        else 0
                                    end
                                  ),
                                0                 -- por si avaluo < monto cambio tasa
                              )
                            / 2)                  -- obtiene cuota semestral
                       / 2) * 2                   -- redondea a par superior
           end adicional_calc,

           -- sobretasa calculada
           case when sne.id_param is not null -- sobretasa solo para SNE (TODO: confirmar!)
                 and sne.tiene_sobretasa = 1     -- no excluido de sobretasa
                 and coalesce(p.cod_ubicacion, pc.cod_ubicacion) = 'U'
                 and not ((coalesce(pc.anulacion_sobretasa, '_') like '%T%' or
                           coalesce(pc.anulacion_sobretasa, '_') like '%U%'
                          ) 
                          and (p.tipo = 'BC' or coalesce(pc.tiene_bien_comun, 0) = 1)
                         ) 

                 and l_incluye_sobretasa = 1
                 -- en sim 0, consideramos sobretasa si es que en cuota vigente hay sobretasa
                 -- (dado que no contamos con lista de predios excluidos de sobretasa)
                 and (pp.es_simulacion0 = 0 or c.sobretasa > 0)
               then sag.cuota_semestral
               else 0
           end sobretasa_calc,

           -- beneficio adulto mayor
           bam.contribucion_neta neta_bam,
           bam.contribucion_adicional adicional_bam,
           bam.contribucion_sobretasa sobretasa_bam,

           -- tiene_bam
           case when bam.contribucion_neta is null 
                 and bam.contribucion_adicional is null 
                 and bam.contribucion_sobretasa is null 
                then 0 
                else 1 
           end as tiene_bam,
           coalesce(bam.contribucion_neta, 0)
           + coalesce(bam.contribucion_adicional, 0)
           + coalesce(bam.contribucion_sobretasa, 0) as cuota_bam

      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_catastro.predio pc
            on pc.id_catastro = s.id_catastro
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0 then s.eac else pc.eac_base end
      join av30_simulacion.predio p
            on p.id_proceso = s.id_avaluo
           and p.rol = pc.rol 
      join av30_simulacion.cuota_base cb
            on cb.id_proceso = s.id
           and cb.rol = p.rol 
      join av30_simulacion.cuota_sag sag
            on sag.id_proceso = s.id
           and sag.rol = p.rol 
      left join av30_param_giro.bam bam
            on bam.id_param = s.id_param_bam
           and bam.rol = pc.rol
           -- 14/01/2026: se elimina la siguiente condicion desde EAC 2026
           and (pc.cod_destino = 'H' -- BAM solo aplica a predios habitacionales
                or e.ano >= 2026)
      left join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
           and sne.rol = p.rol 
      -- la aplicacion de sobretasa se integra en av30_param_predio.sne (columna tiene_sobretasa),
      -- por simplicidad
      -- left join av30_param_giro.sin_sobretasa n
      --       on n.id_param = s.id_param_sin_sobretasa
      --      and n.rol = pc.rol
      left join av30_catastro.catastro_cuota cc 
            on pp.es_simulacion0 = 1
           and cc.id_catastro = s.id_catastro
           and cc.activo = 1
      left join av30_catastro.cuota c 
            on pp.es_simulacion0 = 1
           and c.id_catastro_cuota = cc.id
           and c.rol = p.rol
           and c.num_cuota = 1 
      left join av30_general.cambio_moneda ipc 
            on pp.es_simulacion0 = 1
           and ipc.moneda1 = e.moneda
           and ipc.moneda2 = cc.moneda

     where s.id = p_id_proceso) t
     where t.neta_calc + t.adicional_calc + t.sobretasa_calc > 0
       and (t.tiene_bam = 0 or t.cuota_bam > 0);

    set l_cuota = 2;
    while l_cuota <= l_num_cuotas do
        insert into av30_simulacion.cuota_semestral (
               id_proceso,
               rol,
               es_futuro,
               ano_eac,
               cuota,
               sin_alza_gradual,
               neta_calc,
               adicional_calc,
               sobretasa_calc)
        select c.id_proceso,
               c.rol,
               c.es_futuro,
               c.ano_eac,
               c.cuota + 1,
               c.sin_alza_gradual,
               -- round(least(round(c.neta_calc * 1.1), c.sin_alza_gradual) / 2) * 2, 
               round(least(round(c.neta_calc * (1 + e.max_incremento_cuota_n)), c.sin_alza_gradual) / 2) * 2, 
               c.adicional_calc,
               c.sobretasa_calc
          from av30_proceso.proceso s
          join av30_proceso.eac e
                on e.eac = s.eac
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
          join av30_simulacion.cuota_semestral c
                on c.id_proceso = s.id
               and c.rol = p.rol
               and c.cuota = l_cuota - 1
         where s.id = p_id_proceso;

        set l_cuota = l_cuota + 1;
    end while;
end;
//

delimiter ;
