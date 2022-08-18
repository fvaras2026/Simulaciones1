use avaluo20;

delimiter ;
drop procedure if exists calcula_avaluo_proyectado;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_proyectado(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- Calcula SIMULACION.AVALUO_EXENTO_HAB_PROYECTADO y SIMULACION.AVALUO_CAMBIO_TASA_PROYECTADO:
    --   SIMULACION.AVALUO_TOTAL_ANTERIOR = sum(SIM_PREDIO.AVALUO_TOTAL_ANTERIOR), omitiendo partes, 
    --       bienes comunes, y predios con ANO_VIGENCIA_DESDE (confirmar) >= EAC.ANO
    --   SIMULACION.AVALUO_TOTAL = sum(SIM_PREDIO.AVALUO_TOTAL), omitiendo partes, 
    --       bienes comunes, y predios con ANO_VIGENCIA_DESDE (confirmar) >= EAC.ANO
    --   SIMULACION.VARIACION_AVALUO = AVALUO_TOTAL / AVALUO_TOTAL_ANTERIOR
    --   SIMULACION.AVALUO_EXENTO_HAB_PROYECTADO = SIMULACION.VARIACION_AVALUO * EAC.AVALUO_EXENTO_HAB_ANTERIOR
    --   SIMULACION.AVALUO_CAMBIO_TASA_PROYECTADO = SIMULACION.VARIACION_AVALUO * EAC.AVALUO_CAMBIO_TASA_ANTERIOR

    declare l_avaluo_total_anterior decimal(20,2); 
    declare l_avaluo_total decimal(20,2); 
    declare l_count int; 

    if tarea_cerrada(p_id_proceso, '0', 'calcula_avaluo_proyectado') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado');

    call inicia_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado, select sum(predio.avaluo_total)');

    select sum(p.avaluo_total_anterior), sum(p.avaluo_total)
      into l_avaluo_total_anterior, l_avaluo_total
      from predio p
      join proceso s on s.id = p_id_proceso
      join eac e on e.eac = s.eac
     where p.id_proceso = p_id_proceso
       and p.tipo not in ('BC', 'PA')
       and p.ano_vigencia_desde < e.ano;

    call cierra_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado, select sum(predio.avaluo_total)');

    call inicia_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado, update proceso[avaluo_total_anterior,avaluo_total]');

    update proceso p
      join eac e on e.eac = p.eac
       set p.avaluo_total_anterior = l_avaluo_total_anterior,
           p.avaluo_total = l_avaluo_total
     where p.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado, update proceso[avaluo_total_anterior,avaluo_total]');
    
    call inicia_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado, insert proceso_tasa');

    insert into proceso_tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           tasa,
           descripcion)
    select p_id_proceso,
           pt.cod_comuna,
           pt.cod_destino,
           pt.desde_avaluo * coalesce(p.variacion_avaluo, 1),
           pt.hasta_avaluo * coalesce(p.variacion_avaluo, 1),
           0,
           tasa,
           'tasas proyectadas'
      from proceso_tasa pt
      join proceso p
            on p.id = p_id_proceso
     where pt.id_proceso = -1;
        
    call cierra_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado, insert proceso_tasa');
    call cierra_tarea(p_id_proceso, '0', 'calcula_avaluo_proyectado');
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_proyectado('14', 0);
    select *
      from simulacion
	 where eac = '14'
       and simulacion = 0;
*/
