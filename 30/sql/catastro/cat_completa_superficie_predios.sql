delimiter ;
drop procedure if exists avaluo30.cat_completa_superficie_predios;
drop procedure if exists avaluo30.completa_superficie_predios;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_completa_superficie_predios(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_catastro, '0', 'cat_completa_superficie_predios') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_catastro, '0', 'cat_completa_superficie_predios');

    -- para predios con superficie null
    update av30_catastro.predio p
       set p.superficie = (select coalesce(sum(l.superficie), 0)
                             from av30_catastro.linea l
                            where l.id_catastro = p_id_catastro
                              and l.rol = p.rol
                              and l.tipo_terreno = 1)
     where p.id_catastro = p_id_catastro
       and p.superficie is null;
 
    call cierra_tarea(p_id_catastro, '0', 'cat_completa_superficie_predios');
end;
//

delimiter ;
