use avaluo20;

delimiter ;
drop procedure if exists calcula_avaluo_total;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_total(
    p_id_simulacion int,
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

    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_total') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_total');

    -- se calcula avaluo de lineas (terreno y construccion)
    update predio pre
      join (select l.rol,
                   sum(case when l.tipo_terreno      = 1 then l.avaluo else 0 end) avaluo_terreno,
                   sum(case when l.tipo_construccion = 1 then l.avaluo else 0 end) avaluo_construccion
              from linea l
             where l.id_simulacion = p_id_simulacion 
               and l.cod_comuna = p_cod_comuna
             group by l.rol) lin 
            on pre.id_simulacion = p_id_simulacion and
               pre.rol = lin.rol
       set pre.avaluo_terreno      = coalesce(lin.avaluo_terreno, 0),
           pre.avaluo_construccion = coalesce(lin.avaluo_construccion, 0)
     where pre.id_simulacion = p_id_simulacion
       and pre.cod_comuna = p_cod_comuna;

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_total');
end;
//

delimiter ;
