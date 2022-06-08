use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_condicion_especial;

delimiter //
create procedure calcula_factor_condicion_especial(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Registra factor de condicion especial (default 1)
    -- SIM_LINEA.FACTOR_CONDICION = CONDICION_LINEA_CONSTRUCCION.FACTOR

    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_factor_condicion_especial') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_condicion_especial');

    update linea lin
      join condicion_linea_construccion clc
            on clc.cod_condicion = lin.cod_condicion
       set lin.factor_condicion_calc = clc.factor
     where lin.id_simulacion = p_id_simulacion
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, concat('calcula_factor_condicion_especial() finalizado, comuna ', p_cod_comuna));
    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_condicion_especial');
end;
//

delimiter ;
