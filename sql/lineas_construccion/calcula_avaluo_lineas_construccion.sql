delimiter ;
drop procedure if exists calcula_avaluo_lineas_construccion;

delimiter //
create procedure calcula_avaluo_lineas_construccion(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula avaluo de linea (de construccion), SIM_LINEA.AVALUO
    --   SIM_LINEA.VALOR_UNITARIO = CALIDAD.VALOR_UF 
    --                            * SIMULACION.FACTOR_LINEA_CONSTRUCCION 
    --                            * SIMULACION.UF
    --   SIM_LINEA.AVALUO = SUPERFICIE 
    --                    * VALOR_UNITARIO 
    --                    * FACTOR_DEPRECIACION 
    --                    * FACTOR_GUIA_COMERCIAL 
    --                    * FACTOR_CORRECTOR_COMERCIAL 
    --                    * FACTOR_COMUNAL 
    --                    * FACTOR_CONDICION 
    --                    * FACTOR_OTROS
    --   SIM_LINEA.AVALUO es una columna calculada

    call calcula_factor_comercial(         p_eac, p_simulacion);
    call calcula_factor_comunal(           p_eac, p_simulacion);
    call calcula_factor_condicion_especial(p_eac, p_simulacion);
    call calcula_factor_depreciacion(      p_eac, p_simulacion);

    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join simulacion sim
            on sim.eac = p_eac
           and sim.simulacion = p_simulacion
           
      join calidad cal
            on cal.eac = p_eac
           and cal.simulacion = p_simulacion
           and cal.cod_clase = lin.cod_clase
           and cal.calidad = lin.calidad

       set lin.valor_unitario = cal.valor_uf * sim.factor_linea_construccion * sim.uf

     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

end;
//

delimiter ;
