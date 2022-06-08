use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_comunal;

delimiter //
create procedure calcula_factor_comunal(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Registra factor comunal (default 1)
    -- SIM_LINEA.FACTOR_COMUNAL = GRUPO_COMUNAL.FACTOR, para comuna correspondiente

    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_factor_comunal') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_comunal');

    update linea lin
      join comuna_grupo_comunal cgc
            on cgc.id_simulacion = p_id_simulacion
           and cgc.cod_comuna = lin.cod_comuna
      join grupo_comunal gco
            on gco.id_simulacion = p_id_simulacion
           and gco.cod_grupo_comunal = cgc.cod_grupo_comunal
       set lin.factor_comunal_calc = gco.factor
     where lin.id_simulacion = p_id_simulacion
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, concat('calcula_factor_comunal() finalizado, comuna ', p_cod_comuna));
    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_comunal');
end;
//

delimiter ;
