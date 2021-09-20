delimiter ;
drop procedure if exists calcula_factor_excepcional;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_excepcional(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor caso excepcional, SIM_LINEA.COD_EXCEPCION, SIM_LINEA.FACTOR_EXCEPCION (datos vienen de catastro) (default 1)
    -- si COD_EXCEPCION in (19,20,25,31,36,55,56,61,62,63,66,67,68,69,70,81,82,83,84,91,92)
    --     COD_EXCEPCION = 0, FACTOR_EXCEPCION = 1
    -- COD_EXCEPCION y FACTOR_EXCEPCION se sobre-escriben desde FACTOR_PREDIO_AH, con match (comuna,manzana,predio,ah)
    null;
end;
//

delimiter ;
