delimiter ;
drop procedure if exists calcula_factor_altura;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_altura(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor altura, SIM_LINEA.FACTOR_ALTURA (default 1)
    -- se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah)
    -- si (FACTOR_ALTURA.FACTOR < 1 and SIM_PREDIO.PISO_MAXIMO <= SIMULACION.PISO_REF) 
    -- or (FACTOR_ALTURA.FACTOR > 1 and SIM_PREDIO.PISO_MAXIMO > SIMULACION.PISO_REF)
    --      SIM_LINEA.FACTOR_ALTURA = FACTOR_ALTURA.FACTOR
    null;
end;
//

delimiter ;
