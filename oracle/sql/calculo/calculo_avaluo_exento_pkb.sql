create or replace package body avl_calculo.calculo_avaluo_exento_pkg as

procedure calcula_avaluo_exento(
    p_id_calculo integer 
) is
begin
    calcula_monto_exencion(p_id_calculo);
    calcula_exencion_coeficiente(p_id_calculo);
    calcula_exencion_destino(p_id_calculo);
    calcula_exencion_hijos(p_id_calculo);
    totaliza_avaluo_exento(p_id_calculo);
    commit;
    -- TODO: agregar calculo de exencion lineas (para agricola)
end calcula_avaluo_exento;

function contempla_monto_exencion(
    p_id_calculo integer 
) return integer is
    l_contempla_monto_exencion integer;
begin
    select s.contempla_monto_exencion
      into l_contempla_monto_exencion 
      from avl_calculo.calculo c
      join avl_proceso.proceso p on p.id = c.id_proceso
      join avl_eac.reavaluo r on r.id = p.id_reavaluo
      join avl_eac.serie s on s.codigo = r.cod_serie
     where c.id = p_id_calculo;
    
    return l_contempla_monto_exencion;
end contempla_monto_exencion;

procedure calcula_exencion_coeficiente(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.exencion_coeficiente(
           id_calculo,
           rol_cnp,
           avaluo_total,
           cod_exencion,
           ano_exencion,
           coef_exencion)
    select distinct
           c.id,
           a.rol_cnp,
           a.avaluo_total,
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
      join avl_calculo.avaluo_total a
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
      join avl_proceso.exencion_predio ep
            on ep.id_proceso = c.id_proceso
           and ep.rol_cnp = a.rol_cnp
           and (ep.ano_exencion is null or ep.ano_exencion >= r.ano) -- descarta exenciones vencidas
      join avl_param.exencion_predios eps
            on eps.codigo = ep.cod_exencion
           and (eps.exencion_dfl2 = 0 or p.cod_destino = 'H')        -- descarta exenciones dfl2 para predios no habitacionales 
      left join avl_proceso.exencion_predio ep0                      -- para determinar que se escoge mejor exencion 
            on ep0.id_proceso = c.id_proceso
           and ep0.rol_cnp = a.rol_cnp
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
       and eps0.codigo is null; -- no hay eps0 mejor que eps => eps es el mejor (max coeficiente)
end calcula_exencion_coeficiente;

procedure calcula_exencion_destino(
    p_id_calculo integer 
) is
begin
    if contempla_monto_exencion(p_id_calculo) = 1 then
        -- exencion destino correspondiente
        insert into avl_calculo.exencion_destino(
               id_calculo,
               rol_cnp,
               cod_destino,
               avaluo_total,
               avaluo_exento)
        select c.id,
               p.rol_cnp,
               t.cod_destino,
               a.avaluo_total,
               least(a.avaluo_total, t.avaluo_hasta) 
          from avl_calculo.calculo c
          join avl_param.parametros parm
                on parm.id = c.id_parametros
          join avl_proceso.predio p
                on p.id_proceso = c.id_proceso
          join avl_calculo.avaluo_total a
                on a.id_calculo = c.id
               and a.rol_cnp = p.rol_cnp
          join avl_param.tasa t
                on t.id_param = parm.id_param_tasa
               and (t.cod_destino = p.cod_destino
                    -- alternativas adicionales en destino habitacional
                    or (t.cod_destino = 'H' and 
                        p.otro like '%H%' and 
                        a.avaluo_total <= t.avaluo_hasta) 
                   )
               and t.tasa = 0
               -- condicion adicional para destino habitacional: tipo no es bien comun ni hijo
               and (t.cod_destino <> 'H' or (p.es_bien_comun = 0 and p.es_predio_hijo = 0))
         where c.id = p_id_calculo;

        -- exencion para todo destino
        insert into avl_calculo.exencion_destino(
               id_calculo,
               rol_cnp,
               cod_destino,
               avaluo_total,
               avaluo_exento)
        select c.id,
               p.rol_cnp,
               t.cod_destino,
               a.avaluo_total,
               least(a.avaluo_total, t.avaluo_hasta) 
          from avl_calculo.calculo c
          join avl_param.parametros parm
                on parm.id = c.id_parametros
          join avl_proceso.predio p
                on p.id_proceso = c.id_proceso
          join avl_calculo.avaluo_total a
                on a.id_calculo = c.id
               and a.rol_cnp = p.rol_cnp
          join avl_param.tasa t
                on t.id_param = parm.id_param_tasa
               and t.cod_destino = '*'
               and t.tasa = 0
          left join avl_calculo.exencion_destino ed
                on ed.id_calculo = c.id
               and ed.rol_cnp = p.rol_cnp
         where c.id = p_id_calculo
           and ed.id_calculo is null;
    end if;
end calcula_exencion_destino;

procedure calcula_exencion_hijos(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.exencion_hijos(
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento)
    select c.id,
           p.rol_cnp,
           sum(a.avaluo_total),
           sum(e.avaluo_exento)
      from avl_calculo.calculo c
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.es_predio_padre = 1
      join avl_proceso.predio h
            on h.id_proceso = c.id_proceso
           and h.es_predio_hijo = 1
           and h.rol_cnp_padre = p.rol_cnp
      join avl_calculo.avaluo_total a
            on a.id_calculo = c.id
           and a.rol_cnp = h.rol_cnp
      join avl_calculo.exencion_coeficiente e
            on e.id_calculo = c.id
           and e.rol_cnp = h.rol_cnp
     where c.id = p_id_calculo
     group by c.id, p.rol_cnp;
end calcula_exencion_hijos;

/* TODO: agregar calculo de exencion lineas (para agricola)
procedure calcula_exencion_lineas(
    p_id_calculo integer 
) is
begin
end calcula_exencion_lineas;
*/

procedure calcula_monto_exencion(
    p_id_calculo integer 
) is
    l_contempla_monto_exencion integer;
begin
    -- considerar posibilidad de que se indique monto de exencion en parametros,
    -- en ese caso no se calcula
    if contempla_monto_exencion(p_id_calculo) = 1 then
        -- TODO: programar calculo monto exencion
        commit;
    end if;
end calcula_monto_exencion;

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
    select c.id,
           p.rol_cnp,
           a.avaluo_total,
           -- exencion comuna
           case when ce.cod_comuna is null then 0 else a.avaluo_total end,
           -- exencion plenos derechos
           case when round(a.avaluo_total * coalesce(ipc.ipc, 1)) <= parm.monto_exencion_plenos_derechos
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
                   case when round(a.avaluo_total * coalesce(ipc.ipc, 1)) <= parm.monto_exencion_plenos_derechos
                        then a.avaluo_total
                        else 0
                   end
               ),
               a.avaluo_total 
           )
      from avl_calculo.calculo c
      join avl_eac.reavaluo r 
            on r.id = c.id_reavaluo
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
      join avl_calculo.avaluo_total a
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
      left join avl_param.comuna_exenta ce
            on ce.id_param = parm.id_param_comuna_exenta
           and ce.cod_comuna = p.cod_comuna_actual
      left join avl_calculo.exencion_coeficiente ec
            on ec.id_calculo = c.id
           and ec.rol_cnp = p.rol_cnp
      left join avl_calculo.exencion_destino ed
            on ed.id_calculo = c.id
           and ed.rol_cnp = p.rol_cnp
      left join avl_calculo.exencion_hijos eh
            on eh.id_calculo = c.id
           and eh.rol_cnp = p.rol_cnp
      left join avl_general.ipc ipc 
            on ipc.moneda1 = r.moneda
           and ipc.moneda2 = parm.moneda_operacion
     where c.id = p_id_calculo
       and a.avaluo_total > 0
       and (ce.cod_comuna is not null                             or -- comuna exenta
            round(a.avaluo_total * coalesce(ipc.ipc, 1))
              <= parm.monto_exencion_plenos_derechos              or -- exencion plenos derechos
            coalesce(ec.avaluo_exento, 0) > 0                     or -- exencion coeficiente
            coalesce(ed.avaluo_exento, 0) > 0                     or -- exencion destino
            coalesce(eh.avaluo_exento, 0) > 0                        -- exencion hijos
           );
end totaliza_avaluo_exento;

end calculo_avaluo_exento_pkg;
/
