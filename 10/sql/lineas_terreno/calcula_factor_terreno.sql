delimiter ;
drop procedure if exists calcula_factor_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_terreno(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor corrector de terreno, SIM_LINEA.FACTOR_TERRENO (default 1):
    -- si SIM_LINEA.FACTOR_EXCEPCION > 1
    --     SIM_LINEA.FACTOR_TERRENO = FACTOR_EXCEPCION * FACTOR_ALTURA
    -- else
    --     SIM_LINEA.FACTOR_FRENTE_FONDO_SUP = FACTOR_FRENTE_FONDO * FACTOR_SUPERFICIE
    --     SIM_LINEA.FACTOR_TERRENO = min(FACTOR_FRENTE_FONDO_SUP, FACTOR_EXCEPCION) * FACTOR_ALTURA
    
    -- sim_linea.factor_terreno esta definido como columna calculada,
    -- por eso este procedimiento no tiene codigo
    -- (se mantiene la definicion por consistencia con el resto,
    -- como lugar de especificacion)
end;
//

delimiter ;
