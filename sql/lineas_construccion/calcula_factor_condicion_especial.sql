delimiter ;
drop procedure if exists calcula_factor_condicion_especial;

delimiter //
create procedure calcula_factor_condicion_especial(
    p_id_simulacion int
) modifies sql data
begin
    -- Registra factor de condicion especial (default 1)
    -- SIM_LINEA.FACTOR_CONDICION = CONDICION_LINEA_CONSTRUCCION.FACTOR

    update sim_linea lin
      join condicion_linea_construccion clc
            on clc.cod_condicion = lin.cod_condicion
       set lin.factor_condicion = clc.factor
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo = 'CO';
       and lin.tipo_construccion = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_condicion_especial() finalizado');
    commit;
end;
//

delimiter ;
