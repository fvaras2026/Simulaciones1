delimiter ;
drop procedure if exists calcula_factor_guia_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_guia_terreno(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor guia terreno, SIM_LINEA.FACTOR_GUIA_TERRENO (default 1)
    -- si hay match en FACTOR_PREDIO_AH, con logica de match (comuna, manzana, rol, ah)
    --     SIM_LINEA.FACTOR_GUIA_TERRENO = FACTOR_PREDIO_AH.FACTOR_GUIA_TERRENO
    null;
end;
//

delimiter ;
