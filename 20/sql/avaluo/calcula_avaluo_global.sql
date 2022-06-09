use avaluo20;

delimiter ;
drop procedure if exists calcula_avaluo_global;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_global(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_global') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_global');

    -- se registra factor avaluo global
    update predio pre
      join factor_avaluo_global fag
            on fag.id_simulacion = p_id_simulacion
           and fag.eac_origen = pre.eac_base
       set pre.factor_avaluo_global = fag.factor
     where pre.id_simulacion = p_id_simulacion
       and pre.cod_comuna = p_cod_comuna;

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_global');
end;
//

delimiter ;
