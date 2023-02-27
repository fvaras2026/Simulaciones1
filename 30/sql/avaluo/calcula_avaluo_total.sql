use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_total;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_total(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula avaluo predios, SIM_PREDIO.AVALUO_TOTAL (se calcula primero para bienes comunes y partes, luego el resto)
    -- SIM_PREDIO.AVALUO_LINEAS_TERRENO = sum(SIM_LINEA.AVALUO), para lineas terreno
    -- SIM_PREDIO.AVALUO_LINEAS_CONSTRUCCION = sum(SIM_LINEA.AVALUO), para líneas construcción
    -- SIM_PREDIO.AVALUO_TOTAL = AVALUO_LINEAS_TERRENO 
    --                         + AVALUO_LINEAS_CONSTRUCCION 
    --                         + AVALUO_GLOBAL * FACTOR_AVALUO_GLOBAL[eac origen, eac].FACTOR 
    --                         + suma(SIM_PREDIO[parte].AVALUO_TOTAL) 
    --                         + suma(SIM_PREDIO[bien comun].(AVALUO_TOTAL * FACTOR_PRORRATEO))

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_total') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_total');

    -- se calcula avaluo de lineas (terreno y construccion)
    insert into predio_avaluo_lineas(
           id_proceso,
           rol,
           tipo,
           num_lineas,
           avaluo)
    select l.id_proceso,
           l.rol,
           l.tipo,
           count(*),
           sum(l.avaluo)
      from predio_proceso p 
      join linea_avaluo l
            on l.id_proceso = p.id_proceso
           and l.rol = p.rol
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
     group by l.id_proceso,
           l.rol,
           l.tipo;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_total');
end;
//

delimiter ;
