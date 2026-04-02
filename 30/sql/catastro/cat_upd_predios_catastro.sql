delimiter ;
drop procedure if exists avaluo30.cat_upd_predios_catastro;
drop procedure if exists avaluo30.cat_upd_predios_catastro_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_upd_predios_catastro_pais(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_upd_predios_catastro_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, '0', 'cat_upd_predios_catastro_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_upd_predios_catastro(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_upd_predios_catastro_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_upd_predios_catastro(
    p_id_catastro int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_upd_predios_catastro, linea sup maxima') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_upd_predios_catastro, linea sup maxima');

    update av30_catastro.predio p
      join av30_catastro_ext.predio_terreno t
            on t.id_catastro = p_id_catastro
           and t.rol = p.rol
       set p._rol_superficie_maxima = t.rol_superficie_maxima,
           p._num_linea_superficie_maxima = t.num_linea_superficie_maxima,
           p._superficie_maxima = t.superficie
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_upd_predios_catastro, linea sup maxima');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_upd_predios_catastro, piso maximo calculado');

    update av30_catastro.predio p
      join av30_catastro_ext.piso_maximo pm
            on pm.id_catastro = p_id_catastro
           and pm.rol = p.rol
       set p._piso_maximo_calculado = pm.piso_maximo
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_upd_predios_catastro, piso maximo calculado');
end;
//

delimiter ;
