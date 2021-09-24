delimiter ;
drop procedure if exists calcula_factor_depreciacion;

delimiter //
create procedure calcula_factor_depreciacion(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor de depreciacion, SIM_LINEA.FACTOR_DEPRECIACION (default 1)
    -- si LINEA.ANO_CONSTRUCCION < EAC.ANO
    --    SIM_LINEA.FACTOR_DEPRECIACION = 1 - min(CLASE.MAX_DEPRECIACION, (EAC.ANO - LINEA.ANO_CONSTRUCCION) * CLASE.DEPRECIACION)
    
    update sim_linea lin
      join eac
            on eac.eac = p_eac
      join clase cla
            on cla.eac = p_eac
           and cla.simulacion = p_simulacion
           and cla.cod_clase = lin.cod_clase
       set lin.factor_depreciacion = 1 - least(cla.max_depreciacion, (eac.ano - lin.ano_construccion) * cla.depreciacion)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO'
       and lin.ano_construccion < eac.ano;
end;
//

delimiter ;
