delimiter ;
drop procedure if exists avaluo30.cat_delete;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.cat_delete(
    p_id_catastro int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by codigo;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    comuna_loop: loop        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        -- TODO: agregar comuna a condiciones de delete's, en los casos que falta

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.cuota');
        delete from av30_catastro.cuota 
         where id_catastro_cuota in 
                   (select id
                      from av30_catastro.catastro_cuota
                     where id_catastro = p_id_catastro);
        delete from av30_catastro.catastro_cuota where id_catastro = p_id_catastro;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.cuota');
        commit;

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.cuota_sag');
        delete from av30_catastro.cuota_sag
         where id_catastro_cuota_sag in 
                   (select id
                      from av30_catastro.catastro_cuota_sag
                     where id_catastro = p_id_catastro);
        delete from av30_catastro.catastro_cuota_sag where id_catastro = p_id_catastro;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.cuota_sag');
        commit;

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.bien_comun');
        delete from av30_catastro.bien_comun where id_catastro = p_id_catastro;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.bien_comun');
        commit;

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.linea');
        delete l 
          from av30_catastro.linea l 
          join av30_catastro.predio p
                on p.id_catastro = l.id_catastro
               and p.rol = l.rol 
               and p.cod_comuna = l_cod_comuna
         where l.id_catastro = p_id_catastro;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.linea');
        commit;

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.predio_exencion');
        delete e
          from av30_catastro.predio_exencion e 
          join av30_catastro.predio p
                on p.id_catastro = e.id_catastro
               and p.rol = e.rol 
               and p.cod_comuna = l_cod_comuna
         where e.id_catastro = p_id_catastro;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.predio_exencion');
        commit;

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro_ext.predio');
        delete e 
          from av30_catastro_ext.predio e 
          join av30_catastro.predio p
                on p.id_catastro = e.id_catastro
               and p.rol = e.rol 
               and p.cod_comuna = l_cod_comuna
         where e.id_catastro = p_id_catastro;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro_ext.predio');
        commit;

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro_ext.predio_terreno');
        delete e 
          from av30_catastro_ext.predio_terreno e 
          join av30_catastro.predio p
                on p.id_catastro = e.id_catastro
               and p.rol = e.rol 
               and p.cod_comuna = l_cod_comuna
         where e.id_catastro = p_id_catastro;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro_ext.predio_terreno');
        commit;

        call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.predio');
        delete from av30_catastro.predio where id_catastro = p_id_catastro and cod_comuna = l_cod_comuna;
        call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.predio');
        commit;
    end loop;
    close l_cur_comuna;

    call inicia_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.catastro');
    delete from av30_catastro.catastro where id = p_id_catastro;
    call cierra_tarea(p_id_catastro, l_cod_comuna, 'cat_delete: av30_catastro.catastro');
    commit;
end;
//

delimiter ;
