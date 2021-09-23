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
    -- se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah),
    -- y SIM_PREDIO.PISO_MAXIMO between FACTOR_ALTURA.PISO_DESDE and FACTOR_ALTURA.PISO_HASTA

    -- Logica anterior: se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah)
    -- si (FACTOR_ALTURA.FACTOR < 1 and SIM_PREDIO.PISO_MAXIMO <= SIMULACION.PISO_REF) 
    -- or (FACTOR_ALTURA.FACTOR > 1 and SIM_PREDIO.PISO_MAXIMO > SIMULACION.PISO_REF)
    --     SIM_LINEA.FACTOR_ALTURA = FACTOR_ALTURA.FACTOR
    
    -- se registra el factor de altura configurado a nivel de comuna
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_altura fal
            on fal.eac = p_eac
           and fal.simulacion = p_simulacion
           and fal.cod_comuna = pre.cod_comuna
           and fal.cod_ah is null
           and fal.piso_desde <= pre.piso_maximo 
           and (fal.piso_hasta is null or pre.piso_maximo <= fal.piso_hasta)
       set lin.factor_altura = fal.factor
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');

    -- se registra el factor de altura configurado a nivel de area homogenea
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_altura fal
            on fal.eac = p_eac
           and fal.simulacion = p_simulacion
           and fal.cod_comuna = pre.cod_comuna
           and fal.cod_ah = lin.cod_ah
           and fal.piso_desde <= pre.piso_maximo 
           and (fal.piso_hasta is null or pre.piso_maximo <= fal.piso_hasta)
       set lin.factor_altura = fal.factor
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
end;
//

delimiter ;
