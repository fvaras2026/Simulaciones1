delimiter ;
drop procedure if exists elimina_sim_lineas;
drop procedure if exists elimina_sim_predios;

delimiter //
create 
-- definer = jnavarro 
procedure elimina_sim_lineas(
    p_id_simulacion int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        delete from sim_linea
         where id_simulacion = p_id_simulacion
           and cod_comuna = l_cod_comuna;

        insert into log(texto) values(concat('informacion lineas comuna ', l_cod_comuna, ' eliminada'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_sim_lineas() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure elimina_sim_predios(
    p_id_simulacion int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        delete from sim_linea
         where id_simulacion = p_id_simulacion
           and cod_comuna = l_cod_comuna;

        delete from sim_contribuciones2
         where id_simulacion = p_id_simulacion
           and cod_comuna = l_cod_comuna;

        delete from sim_predio 
         where id_simulacion = p_id_simulacion
           and cod_comuna = l_cod_comuna;

        insert into log(texto) values(concat('informacion predios comuna ', l_cod_comuna, ' eliminada'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_sim_predios() finalizado');
    commit;
end;
//

delimiter ;
