create or replace package body avl_calculo.calculo_avaluo_exento_pkg as

procedure calcula_avaluo_exento(
    p_id_calculo integer 
) is
begin
    calcula_monto_exencion(p_id_calculo);
    commit;
    -- TODO: agregar calculo de exencion lineas (para agricola)
end calcula_avaluo_exento;

procedure calcula_exencion_destino(
    p_id_calculo integer 
) is
begin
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
      join avl_serie.reavaluo r on r.id = p.id_reavaluo
      join avl_serie.serie s on s.codigo = r.cod_serie
     where c.id = p_id_calculo;

    if l_calcula_monto_exencion = 1 then
        -- TODO: programar calculo monto exencion
        commit;
    end if;
end calcula_montos_exencion;

end calculo_avaluo_pkg;
/
