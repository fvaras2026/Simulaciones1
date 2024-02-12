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
    declare l_variacion_avaluo decimal(20,4);
    declare l_ipc decimal(10,6);
    declare l_count int; 

    if tarea_cerrada(p_id_proceso, '0', 'calcula_montos_exencion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion');

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion, select sum(av30_catastro.predio.avaluo)');

    -- lo siguiente genera excepcion si hay mas de un IPC
    -- TODO: confirmar que se genera una excepcion si hay mas de un IPC
    -- TODO: definir como procesar si hay mas de un IPC
    select sum(round(p.avaluo * coalesce(ipc.factor_actualizacion, 1))),
           sum(a.avaluo),
           coalesce(ipc.factor_actualizacion, 1)
      into l_avaluo_vigente, 
           l_avaluo_simulado,
           l_ipc
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac eac on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.tipo not in ('BC', 'PA')
           and (p.ano_vigencia_desde < eac.ano or (p.ano_vigencia_desde <= eac.ano and (s.es_simulacion0 = 1 or coalesce(pp.es_simulacion0, 0) = 1)))
      join av30_proceso.eac eab
            on eab.eac = p.eac_base 
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eab.moneda 
           and ipc.moneda2 = eac.moneda
     where s.id = p_id_proceso
     group by coalesce(ipc.factor_actualizacion, 1);

    call cierra_tarea(p_id_proceso, '0', 'calcula_montos_exencion, select sum(av30_catastro.predio.avaluo)');

    call inicia_tarea(p_id_proceso, '0', 'calcula_montos_exencion, update proceso[monto_exencion,ipc,avaluo_vigente,avaluo_simulado]');

    update av30_proceso.proceso s
      join av30_param_giro.param_tasas pt 
            on pt.eac = s.eac 
           and pt.activo = 1
      join av30_param_giro.param_tramo_tasa t
            on t.id_param_tasas = pt.id
           and t.cod_comuna is null
           and t.cod_destino is null
           and t.tasa_ref = 0
       set s.monto_exencion_base = t.avaluo_hasta,
           s.ipc_eac_base = l_ipc,
           s.avaluo_vigente = l_avaluo_vigente,
           s.avaluo_simulado = l_avaluo_simulado
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'calcula_montos_exencion, update proceso[monto_exencion,ipc,avaluo_vigente,avaluo_simulado]');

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
