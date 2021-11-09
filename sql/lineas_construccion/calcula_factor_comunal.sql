delimiter ;
drop procedure if exists calcula_factor_comunal;

delimiter //
create procedure calcula_factor_comunal(
    p_id_simulacion int
) modifies sql data
begin
    -- Registra factor comunal (default 1)
    -- SIM_LINEA.FACTOR_COMUNAL = GRUPO_COMUNAL.FACTOR, para comuna correspondiente

    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      join comuna_grupo_comunal cgc
            on cgc.id_simulacion = p_id_simulacion
           and cgc.cod_comuna = pre.cod_comuna_actual
      join grupo_comunal gco
            on gco.id_simulacion = p_id_simulacion
           and gco.cod_grupo_comunal = cgc.cod_grupo_comunal
       set lin.factor_comunal = gco.factor
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo = 'CO';
       and lin.tipo_construccion = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_comunal() finalizado');
    commit;
end;
//

delimiter ;
