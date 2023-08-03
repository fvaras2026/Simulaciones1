use avaluo30;

delimiter ;
drop procedure if exists cat_ins_contribuciones;
drop procedure if exists cat_ins_contribuciones_pais;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_contribuciones_pais(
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

    if tarea_cerrada(p_id_proceso, '0', 'cat_ins_contribuciones_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'cat_ins_contribuciones_pais');

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_ins_contribuciones(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'cat_ins_contribuciones_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_contribuciones(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'cat_ins_contribuciones') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_contribuciones');

/*
    -- calculo de cuota sag (punto de partida)
    insert into av30_simulacion.cuota_sag(
           id_proceso,
           rol,
           parte1,
           parte2,
           tasa1,
           tasa2)
    select s.id,
           p.rol,
           -- si piso_avaluo_tasa2 is null -> parte1 = max(0, avaluo_total - max(avaluo_exento, piso_avaluo_tasa1))
           greatest(0,
                    least(g.avaluo, coalesce(g.piso_avaluo_tasa2, g.avaluo))
                    - greatest(coalesce(g.avaluo_exento, 0), coalesce(g.piso_avaluo_tasa1, 0))),
           -- si piso_avaluo_tasa2 is null -> parte2 = max(0, avaluo_total - avaluo_total) = 0
           greatest(0,
                    g.avaluo
                    - greatest(coalesce(g.avaluo_exento, 0), coalesce(g.piso_avaluo_tasa2, g.avaluo))),
           g.tasa1,
           g.tasa2
      from av30_proceso.proceso s
      join av30_simulacion.predio p
            on p.id_proceso = s.id_avaluo
           and p.cod_comuna = p_cod_comuna 
      join av30_simulacion.cuota_base g
            on g.id_proceso = s.id
           and g.rol = p.rol
     where s.id = p_id_proceso;

    -- columna calculada en tabla cuota_sag
    cuota_semestral decimal(20,0) as (
        -- 0.01 porque las tasas son porcentuales
        round(0.01 * (coalesce(tasa1 * parte1, 0) + coalesce(tasa2 * parte2, 0)))
        -- 0.5 para pasar de anual a semestral
        * 0.5),

*/

/*
    -- codigo anterior, generico pero incompleto, basado en tabla tasa
    insert into av30_catastro.giro(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento,
           cuota_sin_alza_gradual
           )
    select p.id_proceso,
           p.rol,
           p.avaluo,
           p.avaluo_exento,
           -- calculamos la cuota sin alza gradual,
           -- dado que al parecer no se encuentra en el DW
           sum(t.tasa 
               * greatest(0, 
                          least(p.avaluo, 
                                coalesce(t.avaluo_hasta, p.avaluo)) 
                          - greatest(t.avaluo_desde, p.avaluo_exento))
               )
           * 0.01 -- tasas son porcentajes
           * 0.5  -- cuota semestral

      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id
           and p.tipo in ('RI', 'RP')
           and p.cod_comuna = p_cod_comuna
      join av30_proceso.tasa t
            on t.eac = s.eac
           -- TODO: revisar, falta considerar comunas exentas, y destinos no indicados,
           --       parece que esto esta ok solo para agricola...
           --       convendria replicar la estructura de av30_param_giro.tasas,
           --       en que se registra el cross join por comuna y destino
           and t.cod_comuna is null
           and t.cod_destino = p.cod_destino
           -- TODO: confirmar que es correcto <= en lugar de < (<= incluye casos con avaluo 0)
           and t.avaluo_desde <= p.avaluo
           and (t.avaluo_hasta is null or t.avaluo_hasta > p.avaluo_exento)
     where s.id = p_id_proceso
     group by 1, 2, 3, 4;
*/
    -- codigo no generico, basado en tabla tasas
    insert into av30_catastro.giro(
           id_proceso,
           rol,
           avaluo,
           avaluo_exento,
           cuota_sin_alza_gradual
           )
    select p.id_proceso,
           p.rol,
           p.avaluo,
           coalesce(p.avaluo_exento, 0),
           -- calculamos la cuota sin alza gradual,
           -- dado que al parecer no se encuentra en el DW
           round((
           -- si avaluo2 is null -> parte1 = max(0, avaluo - max(avaluo_exento, avaluo1))
           t.tasa1 *
           greatest(0,
                    least(p.avaluo, coalesce(t.avaluo2, p.avaluo))
                    - greatest(coalesce(p.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
           + 
           -- si avaluo2 is null -> parte2 = max(0, avaluo - avaluo) = 0
           t.tasa2 *
           greatest(0,
                    p.avaluo
                    - greatest(coalesce(p.avaluo_exento, 0), coalesce(t.avaluo2, p.avaluo)))
           )
           * 0.01 -- tasas son porcentajes (en calculo SAG en simulacion, 
                  -- hay un round luego de esto)
           * 0.5) -- cuota semestral
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_proceso = s.id
           and p.tipo in ('RI', 'RP')
           and p.cod_comuna = p_cod_comuna
      join av30_proceso.tasas t
            on t.eac = s.eac
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino = p.cod_destino
           and t.tasa1 > 0
     where s.id = p_id_proceso;

    insert into av30_catastro.cuota (
           id_proceso,
           rol,
           num_cuota,
           neta,
           sobretasa,
           adicional,
           total)
    select p_id_proceso,
           rol,
           1,
           neta_sem,
           sobretasa_sem,
           adicional_sem,
           coalesce(neta_sem, 0) + coalesce(sobretasa_sem, 0) + coalesce(adicional_sem, 0)
      from av30_stage.giro
     where comuna = p_cod_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_contribuciones');
end;
//

delimiter ;
