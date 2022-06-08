use avaluo20;

delimiter ;
drop procedure if exists completa_superficie_predios;

delimiter //
create 
-- definer = jnavarro 
procedure completa_superficie_predios(
    p_id_simulacion int
)
modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, '0', 'completa_superficie_predios') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, '0', 'completa_superficie_predios');

    -- para predios con superficie null
    update predio p
       set p.superficie = (select coalesce(sum(l.superficie), 0)
                             from linea l
                            where l.id_simulacion = p_id_simulacion
                              and l.rol = p.rol
                              and l.tipo_terreno = 1)
     where p.id_simulacion = p_id_simulacion
       and p.superficie is null;
 
    insert into log(id_simulacion, texto) 
    values(p_id_simulacion, 'update predio set superficie=... where superficie is null');
    call finaliza_tarea(p_id_simulacion, '0', 'completa_superficie_predios');
end;
//

delimiter ;
