delimiter ;
drop procedure if exists calcula_factor_comunal;

delimiter //
create procedure calcula_factor_comunal(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Registra factor comunal (default 1)
    -- SIM_LINEA.FACTOR_COMUNAL = GRUPO_COMUNAL.FACTOR, para comuna correspondiente

    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join comuna_grupo_comunal cgc
            on cgc.eac = p_eac
           and cgc.simulacion = p_simulacion
           and cgc.cod_comuna = pre.cod_comuna
      join grupo_comunal gco
            on gco.eac = p_eac
           and gco.simulacion = p_simulacion
           and gco.cod_grupo_comunal = cgc.cod_grupo_comunal
       set lin.factor_comunal = gco.factor
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';
end;
//

delimiter ;
