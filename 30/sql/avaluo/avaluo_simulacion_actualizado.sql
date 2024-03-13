use avaluo30;

delimiter ;
drop function if exists avaluo30.avaluo_simulacion_actualizado;
drop function if exists avaluo30.avaluo_exento_simulacion_actualizado;

delimiter //
create 
-- definer = jnavarro 
function avaluo30.avaluo_simulacion_actualizado(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_avaluo decimal(20,0);

    select avaluo_simulacion(s.id, p_rol) * coalesce(ipc_sim.factor_actualizacion, 1)
      into l_avaluo
      from av30_proceso.proceso s
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      left join av30_general.cambio_moneda ipc_sim
            on ipc_sim.moneda1 = eac.moneda
           and ipc_sim.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    return l_avaluo;
end;
//

create 
-- definer = jnavarro 
function avaluo30.avaluo_exento_simulacion_actualizado(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_avaluo decimal(20,0);

    select avaluo_exento_simulacion(s.id, p_rol) * coalesce(ipc_sim.factor_actualizacion, 1)
      into l_avaluo
      from av30_proceso.proceso s
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      left join av30_general.cambio_moneda ipc_sim
            on ipc_sim.moneda1 = eac.moneda
           and ipc_sim.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    return l_avaluo;
end;
//

delimiter ;
