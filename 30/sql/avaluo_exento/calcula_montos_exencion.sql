use avaluo30;

delimiter ;
drop procedure if exists calcula_montos_exencion;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_montos_exencion(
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

    declare l_avaluo_vigente decimal(20,2); 
    declare l_avaluo_simulado decimal(20,2); 
    declare l_variacion_avaluo decimal(20,6);
    declare l_count int; 

    if tarea_cerrada(p_id_proceso, '0', 'calcula_montos_exencion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion');

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion, select sum(av30_catastro.predio.avaluo)');

    select sum(p.avaluo), sum(a.avaluo)
      into l_avaluo_vigente, l_avaluo_simulado
      from av30_proceso.proceso s
      join av30_proceso.eac e on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.tipo not in ('BC', 'PA')
           -- TODO: revisar si corresponde < o <=
           -- and p.ano_vigencia_desde < e.ano
           and p.ano_vigencia_desde <= e.ano
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'calcula_montos_exencion, select sum(av30_catastro.predio.avaluo)');

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion, update proceso[avaluo_vigente,avaluo_simulado]');

    update av30_proceso.proceso p
      join av30_proceso.eac e on e.eac = p.eac
       set p.avaluo_vigente = l_avaluo_vigente,
           p.avaluo_simulado = l_avaluo_simulado
     where p.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'calcula_montos_exencion, update proceso[avaluo_vigente,avaluo_simulado]');

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion, update av30_param_giro.tasa[avaluo_desde,avaluo_hasta]');

    set l_variacion_avaluo := l_avaluo_simulado / l_avaluo_vigente;

    update av30_param_giro.tasa
       set avaluo_desde = avaluo_desde * l_variacion_avaluo
     where id_proceso = p_id_proceso
       and avaluo_desde > 0;
        
    update av30_param_giro.tasa
       set avaluo_hasta = avaluo_hasta * l_variacion_avaluo
     where id_proceso = p_id_proceso
       and avaluo_hasta > 0;
        
    call cierra_tarea(p_id_proceso, '0', 'calcula_montos_exencion, update av30_param_giro.tasa[avaluo_desde,avaluo_hasta]');

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion, insert av30_param_giro.tasas');

    -- tasas de comunas exentas
    insert into av30_param_giro.tasas(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1)
    select p_id_proceso,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_param_giro.tasa t1
            on t1.id_proceso = p_id_proceso
           and t1.cod_comuna = c.codigo
           and t1.cod_destino is null;

    -- tasas de destinos particulares
    insert into av30_param_giro.tasas(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2)
    select p_id_proceso,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa,
           t2.avaluo_desde,
           t2.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_param_giro.tasa t1
            on t1.id_proceso = p_id_proceso
           and t1.cod_destino = d.codigo
           and t1.cod_comuna is null
           and t1.tasa > 0
           and (coalesce(t1.cod_destino, '_') <> 'H' or t1.avaluo_hasta is not null)
      left join av30_param_giro.tasa t2
            on t2.id_proceso = t1.id_proceso
           and t2.cod_destino = d.codigo
           and t2.cod_comuna is null
           and t2.tasa > 0
           and t2.avaluo_desde = t1.avaluo_hasta
      left join av30_param_giro.tasas ts
            on ts.id_proceso = p_id_proceso
           and ts.cod_comuna = c.codigo
           and ts.cod_destino = d.codigo
     where ts.cod_comuna is null;

    -- tasas de comunas y destinos generales
    insert into av30_param_giro.tasas(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1)
    select p_id_proceso,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_param_giro.tasa t1
            on t1.id_proceso = p_id_proceso
           and t1.cod_destino is null
           and t1.cod_comuna is null
           and t1.tasa > 0
      left join av30_param_giro.tasas ts
            on ts.id_proceso = p_id_proceso
           and ts.cod_comuna = c.codigo
           and ts.cod_destino = d.codigo
     where ts.cod_comuna is null;

    call cierra_tarea(p_id_proceso, '0', 'calcula_montos_exencion, insert av30_param_giro.tasas');

    call cierra_tarea(p_id_proceso, '0', 'calcula_montos_exencion');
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
