drop function if exists avaluo30.get_monto_exencion_agricola;
drop function if exists avaluo30.get_monto_exencion_habitacional;
drop function if exists avaluo30.get_monto_cambio_tasa;
drop function if exists avaluo30.get_tasa_agricola;
drop function if exists avaluo30.get_tasa_habitacional_tramo1;
drop function if exists avaluo30.get_tasa_habitacional_tramo2;
drop function if exists avaluo30.get_tasa_no_habitacional;

delimiter //

create 
-- definer = jnavarro 
function avaluo30.get_monto_exencion_agricola(
    p_eac varchar(5),
    p_moneda_destino int
) returns decimal(20) deterministic
begin
    declare l_monto_exencion_agricola decimal(20);

    select round(t.avaluo_hasta * coalesce(ipc.factor_actualizacion, 1))
      into l_monto_exencion_agricola
      from av30_proceso.eac eac
      join av30_proceso.tasas_eac t
            on t.eac = eac.eac
           and t.cod_destino = '*'
           and t.tasa = 0
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = p_moneda_destino
     where eac.eac = p_eac;

    return l_monto_exencion_agricola;
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_monto_exencion_habitacional(
    p_eac varchar(5),
    p_moneda_destino int
) returns decimal(20) deterministic
begin
    declare l_monto_exencion_habitacional decimal(20);

    select round(t.avaluo_hasta * coalesce(ipc.factor_actualizacion, 1))
      into l_monto_exencion_habitacional
      from av30_proceso.eac eac
      join av30_proceso.tasas_eac t
            on t.eac = eac.eac
           and t.cod_destino = 'H'
           and t.tasa = 0
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = p_moneda_destino
     where eac.eac = p_eac;

    return l_monto_exencion_habitacional;
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_monto_cambio_tasa(
    p_eac varchar(5),
    p_moneda_destino int
) returns decimal(20) deterministic
begin
    declare l_monto_cambio_tasa decimal(20);

    select round(t.avaluo_hasta * coalesce(ipc.factor_actualizacion, 1))
      into l_monto_cambio_tasa
      from av30_proceso.eac eac
      join av30_proceso.tasas_eac t
            on t.eac = eac.eac
           and t.cod_destino = 'H'
           and t.tasa > 0
           and t.avaluo_hasta is not null
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = p_moneda_destino
     where eac.eac = p_eac;
    
    return l_monto_cambio_tasa;
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_tasa_agricola(
    p_eac varchar(5)
) returns decimal(5,3) deterministic
begin
    declare l_tasa decimal(5,3);

    select t.tasa
      into l_tasa
      from av30_proceso.tasas_eac t
     where t.eac = p_eac
       and t.cod_destino = '*'
       and t.tasa > 0;

    return l_tasa;
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_tasa_habitacional_tramo1(
    p_eac varchar(5)
) returns decimal(5,3) deterministic
begin
    declare l_tasa decimal(5,3);

    select t.tasa
      into l_tasa
      from av30_proceso.tasas_eac t
     where t.eac = p_eac
       and t.cod_destino = 'H'
       and t.tasa > 0
       and t.avaluo_hasta is not null;

    return l_tasa;
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_tasa_habitacional_tramo2(
    p_eac varchar(5)
) returns decimal(5,3) deterministic
begin
    declare l_tasa decimal(5,3);

    select t.tasa
      into l_tasa
      from av30_proceso.tasas_eac t
     where t.eac = p_eac
       and t.cod_destino = 'H'
       and t.tasa > 0
       and t.avaluo_hasta is null;

    return l_tasa;
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_tasa_no_habitacional(
    p_eac varchar(5)
) returns decimal(5,3) deterministic
begin
    declare l_tasa decimal(5,3);

    select t.tasa
      into l_tasa
      from av30_proceso.tasas_eac t
     where t.eac = p_eac
       and t.cod_destino = '*'
       and t.tasa > 0;

    return l_tasa;
end;
//

delimiter ;
