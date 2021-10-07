delimiter ;
drop procedure if exists calcula_avaluo_proyectado;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_proyectado(
    p_id_simulacion int
) modifies sql data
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

    select sum(p.avaluo_total_anterior), sum(p.avaluo_total)
      into l_avaluo_total_anterior, l_avaluo_total
      from sim_predio p
      join simulacion s on s.id = p_id_simulacion
      join eac e on e.eac = s.eac
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA')
       and p.ano_vigencia_desde < e.ano;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_proyectado.select finalizado');
    commit;

    update simulacion sim
      join eac e on e.eac = sim.eac
       set sim.avaluo_total_anterior = l_avaluo_total_anterior,
           sim.avaluo_total = l_avaluo_total
     where sim.id = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_proyectado.update finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_proyectado() finalizado');
    commit;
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
