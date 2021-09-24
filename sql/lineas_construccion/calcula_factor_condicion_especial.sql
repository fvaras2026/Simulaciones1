delimiter ;
drop procedure if exists calcula_factor_condicion_especial;

delimiter //
create procedure calcula_factor_condicion_especial(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Registra factor de condicion especial (default 1)
    -- SIM_LINEA.FACTOR_CONDICION = CONDICION_LINEA_CONSTRUCCION.FACTOR

    update sim_linea lin
      join condicion_linea_construccion clc
            on clc.cod_condicion = lin.cod_condicion
       set lin.factor_condicion = clc.factor
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';
end;
//

delimiter ;
