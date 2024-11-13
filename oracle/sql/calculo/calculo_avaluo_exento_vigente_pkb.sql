create or replace package body avl_calculo.calculo_avaluo_exento_vigente_pkg as

-- Este paquete no sigue el criterio de diseno general, de tipo funcional,
-- en que los calculos se realizan en sentencias insert.
-- En este paquete hay updates, para simplificar el codigo,
-- el criterio general se relaja por 2 motivos:
-- 1. En el futuro este codigo se simplificara, cuando se tenga almacenado
--    el desglose del avaluo exento, y por lo tanto solo sea necesario
--    recalcular el avaluo exento por causal especial.
-- 2. Esta logica opera solamente para los casos de exenciones especiales
--    que vencen en el ano, se espera que sean pocas, por lo tanto esta logica
--    aplica sobre un conjunto de datos reducido.

procedure calcula_avaluo_exento(
    p_id_calculo integer 
) is
begin
    -- inserta predios con exenciones que vencen
    insert into avl_calculo.giro_vigente_actualizado(
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento,
           cuota_sin_alza_gradual) 
    select c.id,
           g.rol_cnp,
           g.avaluo_total,
           0, -- avaluo exento, por calcular
           0  -- cuota sin alza gradual, por calcular
      from avl_calculo.calculo c
      join avl_proceso.proceso p 
            on p.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = p.id_reavaluo
      -- ojo: join con avl_proceso.giro es necesario para tener avaluo_total,
      -- implica que tiene que existir no solo para predios afectos,
      -- sino tambien para exentos, dado que un predio exento por caso especial
      -- podria perder la exencion por vencimiento,
      -- y por lo tanto debe entrar en el conjunto
      join avl_proceso.giro g 
            on g.id_proceso = c.id_proceso
      join avl_proceso.exencion_predio ep
            on ep.id_proceso = c.id_proceso
           and ep.rol_cnp = g.rol_cnp
      left join avl_calculo.giro_vigente_actualizado ga 
            on ga.id_calculo = c.id 
           and ga.rol_cnp = g.rol_cnp
     where c.id = p_id_calculo
       and ep.ano_exencion = r.ano - 1 -- tiene alguna exencion que vence este ano
       and ga.rol_cnp is null;         -- no se ha insertado previamente

    -- inserta predios padre de predios con exenciones que vencen
    insert into avl_calculo.giro_vigente_actualizado(
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento,
           cuota_sin_alza_gradual) 
    select c.id,
           g.rol_cnp,
           g.avaluo_total,
           0, -- avaluo exento, por calcular
           0  -- cuota sin alza gradual, por calcular
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_proceso.exencion_predio ep
            on ep.id_proceso = c.id_proceso
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.rol_cnp = ep.rol_cnp
      join avl_proceso.giro g 
            on g.id_proceso = c.id_proceso
           and g.rol_cnp = p.rol_cnp_padre
      left join avl_calculo.giro_vigente_actualizado ga 
            on ga.id_calculo = c.id 
           and ga.rol_cnp = g.rol_cnp
     where c.id = p_id_calculo
       and ep.ano_exencion = r.ano - 1 -- tiene alguna exencion que vence este ano
       and ga.rol_cnp is null;         -- no se ha insertado previamente

    -- inserta hijos de predios con exenciones que vencen
    insert into avl_calculo.giro_vigente_actualizado(
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento,
           cuota_sin_alza_gradual) 
    select c.id,
           p.rol_cnp,
           p.avaluo_total,
           0, -- avaluo exento, por calcular
           0  -- cuota sin alza gradual, por calcular
      from avl_calculo.calculo c
      join avl_calculo.giro_vigente_actualizado g 
            on g.id_calculo = c.id
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.rol_cnp_padre = g.rol_cnp
      left join avl_calculo.giro_vigente_actualizado ga 
            on ga.id_calculo = c.id
           and ga.rol_cnp = p.rol_cnp
     where c.id = p_id_calculo
       and ga.rol_cnp is null;         -- no se ha insertado previamente

    /*
    calcula_exencion_coeficiente(p_id_calculo);
    calcula_exencion_destino(p_id_calculo);
    calcula_exencion_hijos(p_id_calculo);
    totaliza_avaluo_exento(p_id_calculo);
    */

    commit;
    -- TODO: agregar calculo de exencion lineas (para agricola)
end calcula_avaluo_exento;

procedure calcula_exencion_coeficiente(
    p_id_calculo integer 
) is
begin
    merge into avl_calculo.giro_vigente_actualizado g
    using (
        select distinct
               c.id id_calculo,
               p.rol_cnp,
               ep.cod_exencion,
               ep.ano_exencion,
               eps.coeficiente
          from avl_calculo.calculo c
          join avl_proceso.proceso pr 
                on pr.id = c.id_proceso
          join avl_eac.reavaluo r 
                on r.id = pr.id_reavaluo
          join avl_proceso.predio p 
                on p.id_proceso = c.id_proceso
          join avl_calculo.giro_vigente_actualizado g
                on g.id_calculo = c.id
               and g.rol_cnp = p.rol_cnp 
          join avl_proceso.exencion_predio ep
                on ep.id_proceso = c.id_proceso
               and ep.rol_cnp = p.rol_cnp
               and (ep.ano_exencion is null or ep.ano_exencion >= r.ano) -- descarta exenciones vencidas
          join avl_param.exencion_predios eps
                on eps.codigo = ep.cod_exencion
               and (eps.exencion_dfl2 = 0 or p.cod_destino = 'H')        -- descarta exenciones dfl2 para predios no habitacionales 
          left join avl_proceso.exencion_predio ep0                      -- para determinar que se escoge mejor exencion 
                on ep0.id_proceso = c.id_proceso
               and ep0.rol_cnp = p.rol_cnp
               and ep0.rowid <> ep.rowid
               and (ep0.ano_exencion is null or ep0.ano_exencion >= r.ano)
          left join avl_param.exencion_predios eps0                      -- para determinar que se escoge mejor exencion 
                on eps0.codigo = ep0.cod_exencion
               and (eps0.exencion_dfl2 = 0 or p.cod_destino = 'H')
               and (eps0.coeficiente > eps.coeficiente 
                    or
                    (eps0.coeficiente = eps.coeficiente and 
                     coalesce(ep0.ano_exencion, 3000) > coalesce(ep.ano_exencion, 3000)) 
                    or
                    (eps0.coeficiente = eps.coeficiente and 
                     coalesce(ep0.ano_exencion, 3000) = coalesce(ep.ano_exencion, 3000) and 
                     ep0.cod_exencion < ep.cod_exencion)
                   ) 
         where c.id = p_id_calculo
           and eps0.codigo is null) s
       on (g.id_calculo = s.id_calculo and g.rol_cnp = s.rol_cnp)
     when matched then 
          update set 
              g.cod_exencion = s.cod_exencion,
              g.ano_exencion = s.ano_exencion,
              g.coef_exencion = s.coeficiente,
              g.exencion_coeficiente = s.coeficiente * g.avaluo_total;
end calcula_exencion_coeficiente;

procedure calcula_exencion_comuna(
    p_id_calculo integer 
) is
begin
    merge into avl_calculo.giro_vigente_actualizado g
    using (
        select c.id id_calculo,
               p.rol_cnp
          from avl_calculo.calculo c
          join avl_param.parametros parm
                on parm.id = c.id_parametros
          join avl_proceso.predio p
                on p.id_proceso = c.id_proceso
          join avl_calculo.giro_vigente_actualizado g
                on g.id_calculo = c.id
               and g.rol_cnp = p.rol_cnp 
          join avl_param.comuna_exenta ce
                on ce.id_param = parm.id_param_comuna_exenta
               and ce.cod_comuna = p.cod_comuna_actual
         where c.id = p_id_calculo
         group by c.id, p.rol_cnp) s
       on (g.id_calculo = s.id_calculo and g.rol_cnp = s.rol_cnp)
     when matched then 
          update set g.exencion_comuna = g.avaluo_total;
end calcula_exencion_comuna;

procedure calcula_exencion_destino(
    p_id_calculo integer 
) is
begin
    if avl_calculo.calculo_avaluo_exento_pkg.contempla_monto_exencion(p_id_calculo) = 1 then
        -- exencion destino correspondiente
        merge into avl_calculo.giro_vigente_actualizado g
        using (
            select c.id id_calculo,
                   p.rol_cnp,
                   t.avaluo_hasta monto_exencion
              from avl_calculo.calculo c
              join avl_param.parametros parm
                    on parm.id = c.id_parametros
              join avl_proceso.predio p
                    on p.id_proceso = c.id_proceso
              join avl_calculo.giro_vigente_actualizado g
                    on g.id_calculo = c.id
                   and g.rol_cnp = p.rol_cnp 
              join avl_param.tasa t
                    on t.id_param = parm.id_param_tasa
                   and (t.cod_destino = p.cod_destino
                        -- alternativas adicionales en destino habitacional
                        or (t.cod_destino = 'H' and 
                            p.otro like '%H%' and 
                            g.avaluo_total <= t.avaluo_hasta) 
                       )
                   and t.tasa = 0
                   -- condicion adicional para destino habitacional: tipo no es bien comun ni hijo
                   and (t.cod_destino <> 'H' or (p.es_bien_comun = 0 and p.es_predio_hijo = 0))
             where c.id = p_id_calculo) s
           on (g.id_calculo = s.id_calculo and g.rol_cnp = s.rol_cnp)
         when matched then 
              update set g.exencion_destino = least(g.avaluo_total, s.monto_exencion);

        -- exencion para todo destino
        merge into avl_calculo.giro_vigente_actualizado g
        using (
            select c.id id_calculo,
                   p.rol_cnp,
                   t.avaluo_hasta monto_exencion
              from avl_calculo.calculo c
              join avl_param.parametros parm
                    on parm.id = c.id_parametros
              join avl_proceso.predio p
                    on p.id_proceso = c.id_proceso
              join avl_calculo.giro_vigente_actualizado g
                    on g.id_calculo = c.id
                   and g.rol_cnp = p.rol_cnp 
              join avl_param.tasa t
                    on t.id_param = parm.id_param_tasa
                   and t.cod_destino = '*'
                   and t.tasa = 0
              left join avl_calculo.exencion_destino ed
                    on ed.id_calculo = c.id
                   and ed.rol_cnp = p.rol_cnp
             where c.id = p_id_calculo
               and ed.id_calculo is null) s
           on (g.id_calculo = s.id_calculo and g.rol_cnp = s.rol_cnp)
         when matched then 
              update set g.exencion_destino = least(g.avaluo_total, s.monto_exencion)
               where g.exencion_destino is null; -- aplica solo si no hay exencion para destino particular
    end if;
end calcula_exencion_destino;

procedure calcula_exencion_hijos(
    p_id_calculo integer 
) is
begin
    merge into avl_calculo.giro_vigente_actualizado g
    using (
        select c.id id_calculo,
               p.rol_cnp,
               sum(e.avaluo_exento) avaluo_exento
          from avl_calculo.calculo c
          join avl_proceso.predio p
                on p.id_proceso = c.id_proceso
               and p.es_predio_padre = 1
          join avl_calculo.giro_vigente_actualizado g
                on g.id_calculo = c.id
               and g.rol_cnp = p.rol_cnp 
          join avl_proceso.predio h
                on h.id_proceso = c.id_proceso
               and h.es_predio_hijo = 1
               and h.rol_cnp_padre = p.rol_cnp
          join avl_calculo.giro_vigente_actualizado e
                on e.id_calculo = c.id
               and e.rol_cnp = h.rol_cnp
         where c.id = p_id_calculo
         group by c.id, p.rol_cnp) s
       on (g.id_calculo = s.id_calculo and g.rol_cnp = s.rol_cnp)
     when matched then 
          update set g.exencion_hijos = s.avaluo_exento;
end calcula_exencion_hijos;

procedure calcula_exencion_plenos_derechos(
    p_id_calculo integer 
) is
begin
    update avl_calculo.giro_vigente_actualizado g
       set g.exencion_plenos_derechos = g.avaluo_total
     where g.id_calculo = p_id_calculo 
       and exists(select 1
                    from avl_calculo.calculo c
                    join avl_param.parametros parm
                          on parm.id = c.id_parametros
                   where g.avaluo_total <= parm.monto_exencion_plenos_derechos);
end calcula_exencion_plenos_derechos;

/*
procedure totaliza_avaluo_exento(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.avaluo_exento(
           id_calculo,
           rol_cnp,
           avaluo_total,
           exencion_comuna,
           exencion_plenos_derechos,
           exencion_coeficiente,
           exencion_destino,
           exencion_hijos,
           avaluo_exento)

    merge into avl_calculo.giro_vigente_actualizado g
    using (
        select c.id,
               p.rol_cnp,
               a.avaluo_total,
               -- exencion comuna
               case when ce.cod_comuna is null then 0 else a.avaluo_total end,
               -- exencion plenos derechos
               case when a.avaluo_total <= parm.monto_exencion_plenos_derechos
                    then a.avaluo_total
                    else 0
               end,
               ec.avaluo_exento,  -- exencion coeficiente
               ed.avaluo_exento,  -- exencion destino
               eh.avaluo_exento,  -- exencion hijos
               least( -- asegura que el avaluo exento no supere el avaluo,
                      -- lo que puede ocurrir con el avaluo exento de lineas,
                      -- debido a diferencias en el redondeo (factor rebaja camino
                      -- se aplica sobre la suma, en cambio las exenciones de las lineas
                      -- se aplican sobre cada linea)
                   greatest(
                       coalesce(ec.avaluo_exento, 0), -- exencion coeficiente
                       coalesce(ed.avaluo_exento, 0), -- exencion destino
                       coalesce(eh.avaluo_exento, 0), -- exencion hijos
                       -- exencion comuna
                       case when ce.cod_comuna is null 
                            then 0 
                            else a.avaluo_total 
                       end,
                       -- exencion plenos derechos
                       case when a.avaluo_total <= parm.monto_exencion_plenos_derechos
                            then a.avaluo_total
                            else 0
                       end
                   ),
                   a.avaluo_total 
               )
          from avl_calculo.calculo c
          join avl_param.parametros parm
                on parm.id = c.id_parametros
          join avl_proceso.predio p
                on p.id_proceso = c.id_proceso
          join avl_calculo.giro_vigente_actualizado g
                on g.id_calculo = c.id
               and g.rol_cnp = p.rol_cnp 
          left join avl_param.comuna_exenta ce
                on ce.id_param = parm.id_param_comuna_exenta
               and ce.cod_comuna = p.cod_comuna_cnp
         where c.id = p_id_calculo) s
       on (g.id_calculo = s.id_calculo and g.rol_cnp = s.rol_cnp)
     when matched then 
          update set g.exencion_hijos = s.avaluo_exento;
end totaliza_avaluo_exento;
*/

end calculo_avaluo_exento_vigente_pkg;
/
