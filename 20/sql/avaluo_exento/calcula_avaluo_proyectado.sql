use avaluo20;

delimiter ;
drop procedure if exists calcula_avaluo_proyectado;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_proyectado(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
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

    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_proyectado') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_proyectado');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_proyectado, select sum(predio.avaluo_total)');

    select sum(p.avaluo_total_anterior), sum(p.avaluo_total)
      into l_avaluo_total_anterior, l_avaluo_total
      from predio p
      join simulacion s on s.id = p_id_simulacion
      join eac e on e.eac = s.eac
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA')
       and p.ano_vigencia_desde < e.ano;

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_proyectado, select sum(predio.avaluo_total)');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_proyectado, update simulacion.[avaluo_total_anterior,avaluo_total]');

    update simulacion sim
      join eac e on e.eac = sim.eac
       set sim.avaluo_total_anterior = l_avaluo_total_anterior,
           sim.avaluo_total = l_avaluo_total
     where sim.id = p_id_simulacion;

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_proyectado, update simulacion.[avaluo_total_anterior,avaluo_total]');
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_proyectado');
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
