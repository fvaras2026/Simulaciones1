drop function if exists avaluo30.get_monto_exencion_habitacional;
drop function if exists avaluo30.get_monto_cambio_tasa;
drop function if exists avaluo30.get_tasa_habitacional_tramo1;
drop function if exists avaluo30.get_tasa_habitacional_tramo2;
drop function if exists avaluo30.get_tasa_no_habitacional;

delimiter //

create 
-- definer = jnavarro 
function avaluo30.get_monto_exencion_habitacional(
    p_eac varchar(5)
) returns decimal(20) deterministic
begin
    declare l_monto_exencion_habitacional decimal(20);

    select t.avaluo_hasta
      into l_monto_exencion_habitacional
      from av30_proceso.tasas_eac t
     where t.eac = p_eac
       and t.cod_destino = 'H'
       and t.tasa = 0;

    return l_monto_exencion_habitacional;
end;
//

create 
-- definer = jnavarro 
function avaluo30.get_monto_cambio_tasa(
    p_eac varchar(5)
) returns decimal(20) deterministic
begin
    declare l_monto_cambio_tasa decimal(20);

    select t.avaluo_hasta
      into l_monto_cambio_tasa
      from av30_proceso.tasas_eac t
     where t.eac = p_eac
       and t.cod_destino = 'H'
       and t.tasa > 0
       and t.avaluo_hasta is not null;

    return l_monto_cambio_tasa;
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
       and t.cod_destino = '*';

    return l_tasa;
end;
//

delimiter ;
