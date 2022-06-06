use avaluo20;

delimiter ;
drop procedure if exists cat_corrige_superficie_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure cat_corrige_superficie_lineas(
    p_id_simulacion int
)
modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, '0', 'cat_corrige_superficie_lineas') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_simulacion, '0', 'cat_corrige_superficie_lineas');

    -- correcciones a archivos de entrada
    update linea set superficie = 10 where id_simulacion = p_id_simulacion and rol = '053020120300131' and tipo = 'CO' and num_linea = 1;
    update linea set superficie = 15 where id_simulacion = p_id_simulacion and rol = '082060007600027' and tipo = 'CO' and num_linea = 1;
    update linea set superficie = 10 where id_simulacion = p_id_simulacion and rol = '151050511600482' and tipo = 'CO' and num_linea = 1;
 
    insert into log(id_simulacion, texto) 
    values(p_id_simulacion, 'cat_corrige_superficie_lineas procesado');

    call finaliza_tarea(p_id_simulacion, '0', 'cat_corrige_superficie_lineas');
end;
//

delimiter ;
