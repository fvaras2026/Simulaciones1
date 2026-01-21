delimiter ;
drop procedure if exists avaluo30.registra_tasas_proceso;

delimiter //

-- En caso general, se generan los datos en av30_simulacion.tasas,
-- a partir de:
--     serie agricola:
--         exenciones_y_tasas.exencion_agricola
--         exenciones_y_tasas.tasa_agricola
--     serie no agricola:
--         exenciones_y_tasas.exencion_habitacional
--         exenciones_y_tasas.tasa_habitacional_tramo1 
--         exenciones_y_tasas.monto_cambio_tasa
--         exenciones_y_tasas.tasa_habitacional_tramo2 
--         exenciones_y_tasas.tasa_no_habitacional

-- En simulaciones de tipo 0, se generan los datos en av30_simulacion.tasas_eac,
-- tomando los datos se toman desde av30_proceso.tasas_eac.
-- Si param_proceso.calcula_monto_exencion = 1, entonces se considera exenciones_y_tasas
-- para los montos de exencion y cambio de tasa.

-- TODO: completar!
create 
-- definer = jnavarro 
procedure avaluo30.registra_tasas_proceso(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_es_simulacion0 int;
    declare l_calcula_monto_exencion int;
    declare l_serie varchar(5);
    declare l_exencion_habitacional_vigente decimal(20);
    declare l_monto_cambio_tasa_vigente decimal(20);
    declare l_tasa_habitacional_tramo1 decimal(5,3);
    declare l_tasa_habitacional_tramo2 decimal(5,3);
    declare l_tasa_no_habitacional decimal(5,3);
    declare l_avaluo_habitacional_vigente decimal(20);
    declare l_avaluo_habitacional_simulacion decimal(20);
    declare l_exencion_habitacional_simulacion decimal(20);
    declare l_monto_cambio_tasa_simulacion decimal(20);
    declare l_variacion_avaluo_habitacional decimal(5,2);

    if avaluo30.tarea_cerrada(p_id_proceso, '0', 'registra_tasas_proceso') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, '0', 'registra_tasas_proceso');

    select pp.es_simulacion0,
           pp.calcula_monto_exencion,
           eac.serie
      into l_es_simulacion0,
           l_calcula_monto_exencion,
           l_serie
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac
            on eac.eac = s.eac
     where s.id = p_id_proceso;

    -- caso general (no simulacion 0)
    if coalesce(l_es_simulacion0, 0) = 0 then
        if l_serie = 'A' then
            -- serie agricola
            insert into av30_simulacion.tasas (
                   id_proceso,
                   cod_destino,
                   avaluo_desde,
                   tasa)
            select et.id_proceso,
                   '*',
                   et.exencion_agricola,
                   et.tasa_agricola
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;

        elseif l_serie = 'N' then
            -- serie no agricola
            -- por ahora, valores en duro, a falta de corregir modelo, TODO: corregir modelo!
            select --  59143557, -- valor 2025/2 -- avaluo30.get_monto_exencion_habitacional(e.eac_base),
                   -- 211226957, -- valor 2025/2 -- avaluo30.get_monto_cambio_tasa(e.eac_base),
                    60030710, -- valor 2026/1 -- avaluo30.get_monto_exencion_habitacional(e.eac_base),
                   214395361, -- valor 2026/1 -- avaluo30.get_monto_cambio_tasa(e.eac_base),
                   coalesce(s.tasa_baja, 
                            pp.tasa_habitacional_tramo1, 
                            avaluo30.get_tasa_habitacional_tramo1(e.eac_base)),
                   coalesce(s.tasa, 
                            pp.tasa_habitacional_tramo2, 
                            avaluo30.get_tasa_habitacional_tramo2(e.eac_base)),
                   coalesce(s.tasa, 
                            pp.tasa_no_habitacional, 
                            pp.tasa_habitacional_tramo2, 
                            avaluo30.get_tasa_no_habitacional(e.eac_base))
              into l_exencion_habitacional_vigente,
                   l_monto_cambio_tasa_vigente,
                   l_tasa_habitacional_tramo1,
                   l_tasa_habitacional_tramo2,
                   l_tasa_no_habitacional
              from av30_proceso.proceso s
              join av30_proceso.param_proceso pp
                    on pp.id = s.id_param_proceso
              join av30_proceso.eac e
                    on e.eac = s.eac
             where s.id = p_id_proceso;

            insert into av30_simulacion.exenciones_y_tasas(
                   id_proceso,
                   exencion_habitacional_vigente,
                   monto_cambio_tasa_vigente,
                   tasa_habitacional_tramo1,
                   tasa_habitacional_tramo2,
                   tasa_no_habitacional
            ) values (
                   p_id_proceso,
                   l_exencion_habitacional_vigente,
                   l_monto_cambio_tasa_vigente,
                   l_tasa_habitacional_tramo1,
                   l_tasa_habitacional_tramo2,
                   l_tasa_no_habitacional
            );

            -- TODO: permitir definicion de valores via parametros,
            --       por ahora mantenemos tasas,
            --       y calculamos montos de exencion habitacional y de cambio de tasa

            -- calculamos avaluo habitacional vigente y simulacion
            select sum(round(p.avaluo * ipc.factor_actualizacion)),
                   sum(a.avaluo)
              into l_avaluo_habitacional_vigente,
                   l_avaluo_habitacional_simulacion
              from av30_proceso.proceso s
              join av30_proceso.eac eac
                    on eac.eac = s.eac
              join av30_catastro.predio p
                    on p.id_catastro = s.id_catastro
                   and p.tipo not in ('BC', 'PA')
                   and p.ano_vigencia_desde < eac.ano
                   and p.cod_destino = 'H'
              join av30_simulacion.predio_avaluo a
                    on a.id_proceso = s.id_avaluo
                   and a.rol = p.rol 
              left join av30_proceso.eac eab
                    on eab.eac = p.eac_base
              left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
                    on ipc.moneda1 = eab.moneda
                   and ipc.moneda2 = eac.moneda
             where s.id = p_id_proceso;

            set l_variacion_avaluo_habitacional := round(l_avaluo_habitacional_simulacion / l_avaluo_habitacional_vigente, 2);

            -- actualizamos av30_simulacion.exenciones_y_tasas con montos calculados
            update av30_simulacion.exenciones_y_tasas
               set avaluo_habitacional_vigente = l_avaluo_habitacional_vigente,
                   avaluo_habitacional_simulacion = l_avaluo_habitacional_simulacion,
                   /*
                   exencion_habitacional = 
                       round(exencion_habitacional_vigente 
                             * l_avaluo_habitacional_simulacion 
                             / l_avaluo_habitacional_vigente),
                   monto_cambio_tasa = 
                       round(monto_cambio_tasa_vigente 
                             * l_avaluo_habitacional_simulacion 
                             / l_avaluo_habitacional_vigente)
                   */
                   variacion_avaluo_habitacional = l_variacion_avaluo_habitacional,
                   exencion_habitacional = round(l_exencion_habitacional_vigente * l_variacion_avaluo_habitacional),
                   monto_cambio_tasa =  round(l_monto_cambio_tasa_vigente * l_variacion_avaluo_habitacional)
             where id_proceso = p_id_proceso;

/*
-- por hoy (20/01/2026):
            update av30_simulacion.exenciones_y_tasas
               set exencion_habitacional = 60030710, --  59143557
                   monto_cambio_tasa =    214395361  -- 211226957
             where id_proceso = p_id_proceso;
-- hasta aqui por hoy (09/01/2026):
*/

            -- tasa habitacional tramo 1
            insert into av30_simulacion.tasas (
                   id_proceso,
                   cod_destino,
                   avaluo_desde,
                   avaluo_hasta,
                   tasa)
            select et.id_proceso,
                   'H',
                   et.exencion_habitacional,
                   et.monto_cambio_tasa,
                   et.tasa_habitacional_tramo1
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;
    
            -- tasa habitacional tramo 2
            insert into av30_simulacion.tasas (
                   id_proceso,
                   cod_destino,
                   avaluo_desde,
                   tasa)
            select et.id_proceso,
                   'H',
                   et.monto_cambio_tasa,
                   et.tasa_habitacional_tramo2
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;

            -- tasa no habitacional
            insert into av30_simulacion.tasas (
                   id_proceso,
                   cod_destino,
                   avaluo_desde,
                   tasa)
            select et.id_proceso,
                   '*',
                   0,
                   et.tasa_no_habitacional
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;
        end if;

    else
    -- Simulacion 0 (solo si l_calcula_monto_exencion, en caso contrario
    -- el giro se calcula directamente sobre tabla av30_proceso.tasas_eac).
    -- Por ahora, tomo directamente la data de EACs 14 y 15,
    -- TODO: obtener estos datos desde los predios del catastro (EAC base),
    -- dejarlos en una tabla temporal, y hacer join con ella para los inserts que siguen.
        if l_serie = 'A' then
            -- serie agricola, pendiente hasta que se corrija
            -- manejo en duro de EACs 14 y 15
            set l_es_simulacion0 = l_es_simulacion0; --  a modo de pass


        elseif l_serie = 'N' then
            -- serie no agricola
            if l_calcula_monto_exencion = 1 then
                insert into av30_simulacion.tasas_eac (
                       id_proceso,
                       eac,
                       cod_destino,
                       avaluo_desde,
                       avaluo_hasta,
                       tasa)
                select p_id_proceso,
                       te.eac,
                       te.cod_destino,
                       case when te.avaluo_desde = 0 then 0 
                            when te.avaluo_hasta is not null then et.exencion_habitacional 
                            else et.monto_cambio_tasa
                       end av_desde,
                       case when te.avaluo_hasta is null then null
                            else et.monto_cambio_tasa
                       end av_hasta,
                       te.tasa
                  from av30_proceso.tasas_eac te
                  join av30_simulacion.exenciones_y_tasas et
                        on et.id_proceso = p_id_proceso
                 where te.eac in ('14', '15')
                   and te.tasa > 0;
            else
                insert into av30_simulacion.tasas_eac (
                       id_proceso,
                       eac,
                       cod_destino,
                       avaluo_desde,
                       avaluo_hasta,
                       tasa)
                select p_id_proceso,
                       te.eac,
                       te.cod_destino,
                       te.avaluo_desde,
                       te.avaluo_hasta,
                       te.tasa
                  from av30_proceso.tasas_eac te
                 where te.eac in ('14', '15')
                   and te.tasa > 0;
            end if;
        end if;
    end if;

    call avaluo30.cierra_tarea(p_id_proceso, '0', 'registra_tasas_proceso');
end;
//

delimiter ;
