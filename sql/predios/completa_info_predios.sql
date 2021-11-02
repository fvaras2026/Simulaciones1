delimiter ;
drop procedure if exists completa_info_predios;

delimiter //
create 
-- definer = jnavarro 
procedure completa_info_predios(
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

        update sim_predio p
          left join rol_cambio_comuna rcc on rcc.rol_cnp = p.rol
          left join (
               select lt.rol,
                      min(lt.cod_ah) cod_ah,
                      max(lt.factor_altura) factor_altura,
                      max(lt.cod_excepcion) cod_excepcion,
                      max(lt.factor_excepcion) factor_excepcion
                 from sim_linea lt
                where lt.id_simulacion = p_id_simulacion
                  and lt.cod_comuna = l_cod_comuna
                  and lt.tipo in ('TA','TN')
				group by lt.rol) t
                on t.rol = p.rol  
           set p.rol_actual = coalesce(rcc.rol_actual, p.rol),
               p.cod_comuna_actual = coalesce(rcc.cod_comuna_actual, p.cod_comuna),
               p.cod_ah = t.cod_ah,
               p.factor_altura = t.factor_altura,
               p.cod_excepcion = t.cod_excepcion,
               p.factor_excepcion = t.factor_excepcion
         where p.id_simulacion = p_id_simulacion
           and p.cod_comuna = l_cod_comuna;

        insert into log(texto) values(concat('informacion predios comuna ', l_cod_comuna, ' registrada'));
        commit;

        update sim_linea l
          join sim_predio p
                on p.id_simulacion = p_id_simulacion
               and p.rol = l.rol 
           set l.rol_actual = p.rol_actual,
               l.cod_destino_predio = p.cod_destino 
         where l.id_simulacion = p_id_simulacion
           and l.cod_comuna = l_cod_comuna;

        insert into log(texto) values(concat('informacion lineas comuna ', l_cod_comuna, ' registrada'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'completa_info_predios() finalizado');
    commit;
end;
//

delimiter ;
