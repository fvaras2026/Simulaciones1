create or replace package body avl_calculo.calculo_avaluo_exento_pkg as

procedure calcula_avaluo_exento(
    p_id_calculo integer 
) is
begin
    calcula_monto_exencion(p_id_calculo);
    calcula_exencion_comuna(p_id_calculo);
    commit;
    -- TODO: agregar calculo de exencion lineas (para agricola)
end calcula_avaluo_exento;

procedure calcula_exencion_comuna(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.avaluo_exento(
           id_calculo,
           rol_cnp,
           avaluo_total,
           exencion_comuna,
           avaluo_exento)
    select c.id,
           p.rol_cnp,
           a.avaluo_total,
           case when ce.cod_comuna is null then 0 else a.avaluo_total end,
           least( -- asegura que el avaluo exento no supere el avaluo,
                  -- lo que puede ocurrir con el avaluo exento de lineas,
                  -- debido a diferencias en el redondeo (factor rebaja camino
                  -- se aplica sobre la suma, en cambio las exenciones de las lineas
                  -- se aplican sobre cada linea)
               greatest(
                   case when ce.cod_comuna is null then 0 else a.avaluo_total end
               ),
               a.avaluo_total 
           )
      from avl_calculo.calculo c
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
      join avl_calculo.avaluo_total a
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
      left join avl_param.comuna_exenta ce
            on ce.id_param = parm.id_param_comuna_exenta
           and ce.cod_comuna = p.cod_comuna_cnp
     where c.id = p_id_calculo
       and (ce.cod_comuna is not null -- or -- comuna exenta
           );
end calcula_exencion_comuna;

procedure calcula_exencion_destino(
    p_id_calculo integer 
) is
begin
    commit;
end calcula_exencion_destino;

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
    l_calcula_monto_exencion integer;
begin
    select s.calcula_monto_exencion
      into l_calcula_monto_exencion 
      from avl_calculo.calculo c
      join avl_proceso.proceso p on p.id = c.id_proceso
      join avl_eac.reavaluo r on r.id = p.id_reavaluo
      join avl_eac.serie s on s.codigo = r.cod_serie
     where c.id = p_id_calculo;

    if l_calcula_monto_exencion = 1 then
        -- TODO: programar calculo monto exencion
        commit;
    end if;
end calcula_monto_exencion;

end calculo_avaluo_exento_pkg;
/
