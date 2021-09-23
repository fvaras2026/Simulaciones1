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
    -- si COD_EXCEPCION in (19,20,25,26,27,28,29,30,31,32,33,34,35,36,37,38,55,56,57,58,59,60,61,62,63,66,67,68,69,70,74,81,82,83,84,91,92)
    --     COD_EXCEPCION = 99, FACTOR_EXCEPCION = 1
    -- COD_EXCEPCION y FACTOR_EXCEPCION se sobre-escriben desde FACTOR_PREDIO_AH, con match (comuna,manzana,predio,ah)
    
    -- se registra el factor excepcional configurado a nivel de comuna
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.cod_comuna = pre.cod_comuna
           and fpa.cod_ah is null
           and fpa.manzana is null
           and fpa.rol is null
       set lin.cod_excepcion_particular = fpa.cod_excepcion,
           lin.factor_excepcion_particular = fpa.factor_excepcion
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
    
    -- se registra el factor excepcional configurado a nivel de area homogenea
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.cod_comuna = pre.cod_comuna
           and fpa.cod_ah = lin.cod_ah
           and fpa.manzana is null
           and fpa.rol is null
       set lin.cod_excepcion_particular = fpa.cod_excepcion,
           lin.factor_excepcion_particular = fpa.factor_excepcion
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
    
    -- se registra el factor excepcional configurado a nivel de manzana
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.cod_comuna = pre.cod_comuna
           and fpa.cod_ah = lin.cod_ah
           and fpa.manzana = pre.manzana
           and fpa.rol is null
       set lin.cod_excepcion_particular = fpa.cod_excepcion,
           lin.factor_excepcion_particular = fpa.factor_excepcion
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
    
    -- se registra el factor excepcional configurado a nivel de rol
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.rol = pre.rol
       set lin.cod_excepcion_particular = fpa.cod_excepcion,
           lin.factor_excepcion_particular = fpa.factor_excepcion
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
end;
//

delimiter ;
