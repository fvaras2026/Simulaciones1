use avaluo30;

delimiter ;
drop function if exists avaluo30.avaluo_vigente;
drop function if exists avaluo30.avaluo_exento_vigente;

delimiter //

create 
-- definer = jnavarro 
function avaluo30.avaluo_vigente(
    p_id_proceso int, -- id catastro
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_avaluo decimal(20,0);

    select round(p.avaluo * coalesce(ipc_eac.factor_actualizacion, 1))
      into l_avaluo
      from av30_proceso.proceso s
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_proceso = s.id
           and p.rol = p_rol 
      join av30_proceso.eac eab -- eac base (origen)
            on eab.eac = p.eac_base
      left join av30_general.cambio_moneda ipc_eac -- cambio moneda desde eac base a eac
            on ipc_eac.moneda1 = eab.moneda
           and ipc_eac.moneda2 = eac.moneda
     where s.id = p_id_proceso;

    return l_avaluo;
end;
//

create 
-- definer = jnavarro 
function avaluo30.avaluo_exento_vigente(
    p_id_proceso int, -- id catastro
    p_rol varchar(15)
) returns decimal(20,0) deterministic
begin
    declare l_avaluo_exento decimal(20,0);

    select round(
             coalesce(case when p.moneda_avaluo_exento_dw = eac.moneda 
                           then 1.0 
                           else ipc_aex.factor_actualizacion 
                      end, ipc_eac.factor_actualizacion, 1)
             * p.avaluo_exento_dw)
      into l_avaluo_exento
      from av30_proceso.proceso s
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_catastro.predio p
            on p.id_proceso = s.id
           and p.rol = p_rol 
      join av30_proceso.eac eab -- eac base (origen)
            on eab.eac = p.eac_base
      left join av30_general.cambio_moneda ipc_eac -- cambio moneda desde eac base a eac
            on ipc_eac.moneda1 = eab.moneda
           and ipc_eac.moneda2 = eac.moneda
      left join av30_general.cambio_moneda ipc_aex
            on ipc_aex.moneda1 = p.moneda_avaluo_exento_dw
           and ipc_aex.moneda2 = eac.moneda
     where s.id = p_id_proceso;

    return l_avaluo_exento;
end;
//

delimiter ;
