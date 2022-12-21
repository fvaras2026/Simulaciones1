use avaluo20;

-- reav_procesa: procesa reavaluo (sobre una base creada previamente)

delimiter ;
drop procedure if exists procesa_contribuciones;

delimiter //
create 
-- definer = jnavarro
procedure procesa_contribuciones(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- declare l_calcula_cuota_comparacion int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    set autocommit = 0;
    
    -- ciclo por comuna
    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate comuna_loop_2;
        end if;

        if tarea_cerrada(p_id_proceso, l_cod_comuna, 'procesa_contribuciones, calculo contribuciones comuna') then
            iterate comuna_loop_2;
        end if;

        start transaction;
        call inicia_tarea(p_id_proceso, l_cod_comuna, 'procesa_contribuciones, calculo contribuciones comuna');

        -- calcula contribuciones
        call insert_contribuciones(              p_id_proceso, l_cod_comuna);
        -- if l_calcula_cuota_comparacion = 1 then
        --     call calcula_cuota_comparacion(      p_id_proceso, l_cod_comuna);
        -- end if;
        -- call calcula_cuota_base(                 p_id_proceso, l_cod_comuna);
        -- call calcula_cuota_sin_alza_gradual(     p_id_proceso, l_cod_comuna);
        -- call calcula_cuota_adicional(            p_id_proceso, l_cod_comuna);

        -- completa informacion de predios para reportes SAS
        call registra_ah_predios_comuna(         p_id_proceso, l_cod_comuna);
        call registra_factores_predios_comuna(   p_id_proceso, l_cod_comuna);
        call registra_bien_comun_predios_comuna( p_id_proceso, l_cod_comuna);

        call cierra_tarea(p_id_proceso, l_cod_comuna, 'procesa_contribuciones, calculo contribuciones comuna');
        commit;
    end loop;
    close l_cur_comuna;
end;
//

delimiter ;
