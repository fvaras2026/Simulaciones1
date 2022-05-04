delimiter ;
drop procedure if exists update_sim_predios;

delimiter //
create 
-- definer = jnavarro 
procedure update_sim_predios(
    p_id_simulacion int
)
modifies sql data
begin
    declare c_cod_comuna varchar(5);
    declare done int default false;
    declare cur_comuna cursor for
     select cod_comuna
       from comuna
    ;
    
    declare continue handler for not found set done = true;
    
    open cur_comuna;
    read_loop: 
    loop
        
        fetch cur_comuna into c_cod_comuna;
        if done then
            leave read_loop;
        end if;

        /*
        update sim_predio sp
          join stg_predio s
                on s.rol = sp.rol
           set avaluo_terreno_anterior = coalesce(de_mon_avl_ter, 0),
               avaluo_construccion_anterior = coalesce(de_mon_avl_con, 0),
               avaluo_total_anterior = coalesce(de_mon_avl_tot, 0),
               avaluo_exento_anterior = coalesce(de_mon_avl_exe, 0)
         where sp.id_simulacion = p_id_simulacion
           and sp.cod_comuna = c_cod_comuna;
        */
        update sim_predio sp
          join simulacion s
                on s.origen = 'C' -- catastro (falta especificar bien!)
          join sim_predio p
                on p.id_simulacion = s.id
               and p.rol = sp.rol
           set sp.avaluo_terreno_anterior = coalesce(p.avaluo_lineas_terreno, 0),
               sp.avaluo_construccion_anterior = coalesce(p.avaluo_lineas_construccion, 0),
               sp.avaluo_total_anterior = coalesce(p.avaluo_total, 0),
               sp.avaluo_exento_anterior = coalesce(p.avaluo_exento, 0)
         where sp.id_simulacion = p_id_simulacion
           and sp.cod_comuna = c_cod_comuna;
        
        insert into log(texto) values(concat('update sim_predio ', c_cod_comuna, ' realizado'));
        commit;

    end loop;
    
    close cur_comuna;
end;
//

delimiter ;
