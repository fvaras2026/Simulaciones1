delimiter ;
drop procedure if exists completa_predios_sne;

delimiter //
create 
-- definer = jnavarro 
procedure completa_predios_sne(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_catastro, '0', 'completa_predios_sne') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_catastro, '0', 'completa_predios_sne');

    -- se completa sne con predios hijos
    insert into av30_param_predio.sne(id_param, rol)
    select sne.id_param,
        h.rol
    from av30_proceso.proceso s
    join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
        and p.tipo = 'RP'
    join av30_catastro.predio h
            on h.id_catastro = s.id_catastro
        and h.rol_padre = p.rol
        and h.tipo = 'PA'
    join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
        and sne.rol = p.rol
    left join av30_param_predio.sne hs
            on hs.id_param = s.id_param_sne
        and hs.rol = h.rol
    where s.id = p_id_proceso
    and hs.rol is null;

    -- se completa sne con bienes comunes
    insert into av30_param_predio.sne(id_param, rol)
    select distinct 
        sne.id_param,
        bc.rol_bien_comun
    from av30_proceso.proceso s
    join av30_catastro.bien_comun bc 
            on bc.id_catastro = s.id_catastro
    join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
        and p.rol = bc.rol_predio 
    join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
        and sne.rol = p.rol
    left join av30_param_predio.sne bs
            on bs.id_param = s.id_param_sne
        and bs.rol = bc.rol_bien_comun
    where s.id = p_id_proceso
    and bs.rol is null;
 
    call cierra_tarea(p_id_catastro, '0', 'completa_predios_sne');
end;
//

delimiter ;
