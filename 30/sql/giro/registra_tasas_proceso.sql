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

-- En simulaciones de tipo 0, se se toman los datos desde av30_proceso.tasas_eac.
-- TODO: corregir el siguiente comentario, no estamos usando calcula_monto_exencion!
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
    declare l_serie varchar(5);
    declare l_eac varchar(5);
    declare l_moneda_eac int;
    declare l_exencion_agricola decimal(20);
    declare l_exencion_habitacional_vigente decimal(20);
    declare l_monto_cambio_tasa_vigente decimal(20);
    declare l_tasa_agricola decimal(5,3);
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
           eac.serie,
           eac.eac,
           eac.moneda
      into l_es_simulacion0,
           l_serie,
           l_eac,
           l_moneda_eac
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
            select coalesce(pp.monto_exencion,
                            pp.monto_exencion_vigente,
                            avaluo30.get_monto_exencion_agricola(e.eac_base, l_moneda_eac)),
                   coalesce(s.tasa1, 
                            pp.tasa_agricola, 
                            avaluo30.get_tasa_agricola(e.eac_base))
              into l_exencion_agricola,
                   l_tasa_agricola
              from av30_proceso.proceso s
              join av30_proceso.param_proceso pp
                    on pp.id = s.id_param_proceso
              join av30_proceso.eac e
                    on e.eac = s.eac
             where s.id = p_id_proceso;
            
            -- actualizamos av30_simulacion.exenciones_y_tasas con montos en parametros
            insert into av30_simulacion.exenciones_y_tasas(
                   id_proceso,
                   exencion_agricola,
                   tasa_agricola
            ) values (
                   p_id_proceso,
                   l_exencion_agricola,
                   l_tasa_agricola
            );
            
            insert into av30_simulacion.tasas (
                   id_proceso,
                   eac,
                   cod_destino,
                   avaluo_desde,
                   tasa)
            select et.id_proceso,
                   l_eac,
                   '*',
                   et.exencion_agricola,
                   et.tasa_agricola
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;

        elseif l_serie = 'N' then
            -- serie no agricola
            select coalesce(pp.monto_exencion_vigente,
                            avaluo30.get_monto_exencion_habitacional(e.eac_base, l_moneda_eac)),
                   coalesce(pp.monto_cambio_tasa_vigente,
                            avaluo30.get_monto_cambio_tasa(e.eac_base, l_moneda_eac)),
                   pp.monto_exencion,
                   pp.monto_cambio_tasa,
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
                   l_exencion_habitacional_simulacion,
                   l_monto_cambio_tasa_simulacion,
                   l_tasa_habitacional_tramo1,
                   l_tasa_habitacional_tramo2,
                   l_tasa_no_habitacional
              from av30_proceso.proceso s
              join av30_proceso.param_proceso pp
                    on pp.id = s.id_param_proceso
              join av30_proceso.eac e
                    on e.eac = s.eac
             where s.id = p_id_proceso;

            if l_exencion_habitacional_simulacion is not null and 
               l_monto_cambio_tasa_simulacion is not null 
            then
                -- actualizamos av30_simulacion.exenciones_y_tasas con montos en parametros
                insert into av30_simulacion.exenciones_y_tasas(
                       id_proceso,
                       exencion_habitacional,
                       monto_cambio_tasa,
                       tasa_habitacional_tramo1,
                       tasa_habitacional_tramo2,
                       tasa_no_habitacional
                ) values (
                       p_id_proceso,
                       l_exencion_habitacional_simulacion,
                       l_monto_cambio_tasa_simulacion,
                       l_tasa_habitacional_tramo1,
                       l_tasa_habitacional_tramo2,
                       l_tasa_no_habitacional
                );
            else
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
                insert into av30_simulacion.exenciones_y_tasas(
                       id_proceso,
                       avaluo_habitacional_vigente,
                       avaluo_habitacional_simulacion,
                       variacion_avaluo_habitacional,
                       exencion_habitacional_vigente,
                       exencion_habitacional,
                       monto_cambio_tasa_vigente,
                       monto_cambio_tasa,
                       tasa_habitacional_tramo1,
                       tasa_habitacional_tramo2,
                       tasa_no_habitacional
                ) values (
                       p_id_proceso,
                       l_avaluo_habitacional_vigente,
                       l_avaluo_habitacional_simulacion,
                       l_variacion_avaluo_habitacional,
                       l_exencion_habitacional_vigente,
                       round(l_exencion_habitacional_vigente * l_variacion_avaluo_habitacional),
                       l_monto_cambio_tasa_vigente,
                       round(l_monto_cambio_tasa_vigente * l_variacion_avaluo_habitacional),
                       l_tasa_habitacional_tramo1,
                       l_tasa_habitacional_tramo2,
                       l_tasa_no_habitacional
                );
            end if; 

            -- tasa habitacional tramo 1
            insert into av30_simulacion.tasas (
                   id_proceso,
                   eac,
                   cod_destino,
                   avaluo_desde,
                   avaluo_hasta,
                   tasa)
            select et.id_proceso,
                   l_eac,
                   'H',
                   et.exencion_habitacional,
                   et.monto_cambio_tasa,
                   et.tasa_habitacional_tramo1
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;
    
            -- tasa habitacional tramo 2
            insert into av30_simulacion.tasas (
                   id_proceso,
                   eac,
                   cod_destino,
                   avaluo_desde,
                   tasa)
            select et.id_proceso,
                   l_eac,
                   'H',
                   et.monto_cambio_tasa,
                   et.tasa_habitacional_tramo2
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;

            -- tasa no habitacional
            insert into av30_simulacion.tasas (
                   id_proceso,
                   eac,
                   cod_destino,
                   avaluo_desde,
                   tasa)
            select et.id_proceso,
                   l_eac,
                   '*',
                   0,
                   et.tasa_no_habitacional
              from av30_simulacion.exenciones_y_tasas et
             where et.id_proceso = p_id_proceso;
        end if;

    else
        -- simulacion 0
        if l_serie = 'A' then
            -- serie agricola
            insert into av30_simulacion.exenciones_y_tasas(
                   id_proceso,
                   exencion_agricola,
                   tasa_agricola
            )
            select s.id,
                   avaluo30.get_monto_exencion_agricola(eac.eac_base, null), 
                   avaluo30.get_tasa_agricola(eac.eac_base)
              from av30_proceso.proceso s
              join av30_proceso.eac eac
                    on eac.eac = s.eac
             where s.id = p_id_proceso;
        elseif l_serie = 'N' then
            -- serie no agricola
            insert into av30_simulacion.exenciones_y_tasas(
                   id_proceso,
                   exencion_habitacional,
                   monto_cambio_tasa,
                   tasa_habitacional_tramo1,
                   tasa_habitacional_tramo2,
                   tasa_no_habitacional
            )
            select s.id,
                   avaluo30.get_monto_exencion_habitacional(eac.eac_base, null), -- null para obtener valores en moneda original
                   avaluo30.get_monto_cambio_tasa(eac.eac_base, null),
                   avaluo30.get_tasa_habitacional_tramo1(eac.eac_base),
                   avaluo30.get_tasa_habitacional_tramo2(eac.eac_base),
                   avaluo30.get_tasa_no_habitacional(eac.eac_base)
              from av30_proceso.proceso s
              join av30_proceso.eac eac
                    on eac.eac = s.eac
             where s.id = p_id_proceso;
        end if;

        insert into av30_simulacion.tasas (
               id_proceso,
               eac,
               cod_destino,
               avaluo_desde,
               avaluo_hasta,
               tasa)
        select t.id_proceso,
               te.eac,
               te.cod_destino,
               te.avaluo_desde,
               te.avaluo_hasta,
               te.tasa
          from (
        select distinct 
               s.id id_proceso, 
               p.eac_base
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
          join av30_simulacion.predio ps
                on ps.id_proceso = s.id_avaluo
               and ps.rol = p.rol
         where s.id = p_id_proceso) t
          join av30_proceso.tasas_eac te
                on te.eac = t.eac_base
               and te.tasa > 0;
    end if;

    call avaluo30.cierra_tarea(p_id_proceso, '0', 'registra_tasas_proceso');
end;
//

delimiter ;
