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

        -- asocia a predio valores de linea de terreno: cod_ah, factor_altura, cod_excepcion, factor_excepcion
        update sim_predio p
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
           set p.cod_ah = t.cod_ah,
               p.factor_altura = t.factor_altura,
               p.cod_excepcion = t.cod_excepcion,
               p.factor_excepcion = t.factor_excepcion
         where p.id_simulacion = p_id_simulacion
           and p.cod_comuna = l_cod_comuna;

        insert into log(texto) values(concat('update predios 1/3, comuna ', l_cod_comuna, ' registrada'));
        commit;

        update sim_predio p
          join sim_predio_compuesto ch
                on ch.id_simulacion = p_id_simulacion
               and ch.rol_predio = p.rol
          join sim_predio h
                on h.id_simulacion = p_id_simulacion
               and h.cod_comuna = l_cod_comuna
               and h.cod_ah is not null
               and h.tipo = 'PA'
               and h.rol = ch.rol_parte
          left join sim_predio_compuesto ch2
                on ch2.id_simulacion = p_id_simulacion
               and ch2.rol_predio = p.rol
          left join sim_predio h2
                on h2.id_simulacion = p_id_simulacion
               and h2.cod_comuna = l_cod_comuna
               and h2.cod_ah is not null
               and h2.tipo = 'PA'
               and h2.rol = ch2.rol_parte
               and h2.rol != h.rol
               and (coalesce(h2.avaluo_total, 0) > coalesce(h.avaluo_total, 0) or
                    (coalesce(h2.avaluo_total, 0) = coalesce(h.avaluo_total, 0) and h2.rol > h.rol)
                   ) 
		   set p.cod_ah = h.cod_ah
         where p.id_simulacion = p_id_simulacion
           and p.cod_comuna = l_cod_comuna
           and p.cod_ah is null
           and p.tipo = 'RP'
           and h2.rol is null;

        insert into log(texto) values(concat('update predios 2/3, comuna ', l_cod_comuna, ' registrada'));
        commit;

        update sim_predio p
          join sim_participacion_bien_comun bc
                on bc.id_simulacion = p_id_simulacion
               and bc.rol_predio = p.rol
          join sim_predio h
                on h.id_simulacion = p_id_simulacion
               and h.cod_comuna = l_cod_comuna
               and h.cod_ah is not null
               and h.tipo = 'BC'
               and h.rol = bc.rol_bien_comun
          left join sim_participacion_bien_comun bc2
                on bc2.id_simulacion = p_id_simulacion
               and bc2.rol_predio = p.rol
          left join sim_predio h2
                on h2.id_simulacion = p_id_simulacion
               and h2.cod_comuna = l_cod_comuna
               and h2.cod_ah is not null
               and h2.tipo = 'BC'
               and h2.rol = bc2.rol_bien_comun
               and h2.rol != h.rol
               and (coalesce(h2.avaluo_total * bc2.factor_prorrateo, 0) > coalesce(h.avaluo_total * bc.factor_prorrateo, 0) or
                    (coalesce(h2.avaluo_total * bc2.factor_prorrateo, 0) = coalesce(h.avaluo_total * bc.factor_prorrateo, 0) and h2.rol > h.rol)
                   ) 
		   set p.cod_ah = coalesce(p.cod_ah, h.cod_ah),
               p.rol_bc = h.rol,
               p.factor_prorrateo_bc = bc.factor_prorrateo,
               p.avaluo_bc = h.avaluo_total,
               p.avaluo_bc_prorrateado = h.avaluo_total * bc.factor_prorrateo
         where p.id_simulacion = p_id_simulacion
           and p.cod_comuna = l_cod_comuna
           and p.tipo = 'CO'
           and h2.rol is null;

        insert into log(texto) values(concat('update predios 3/3, comuna ', l_cod_comuna, ' registrada'));
        commit;

        update sim_linea l
          join sim_predio p
                on p.id_simulacion = p_id_simulacion
               and p.rol = l.rol 
           set l.rol_actual = p.rol_actual,
               l.cod_destino_predio = p.cod_destino 
         where l.id_simulacion = p_id_simulacion
           and l.cod_comuna = l_cod_comuna;

        insert into log(texto) values(concat('update lineas, comuna ', l_cod_comuna, ' registrada'));
        commit;

    end loop;
    
    close l_cur_comuna;

    -- asocia a predio cod_ah de bien comun, cuando predio.cod_ah es null
    
    /*
    update sim_predio p
      join (
           select pbc.rol_predio rol,
                  min(bc.cod_ah) cod_ah
             from sim_predio bc
             join sim_participacion_bien_comun pbc
                   on pbc.id_simulacion = p_id_simulacion
                  and pbc.rol_bien_comun = bc.rol
            where bc.id_simulacion = p_id_simulacion
              and bc.tipo = 'BC'
              and bc.cod_ah is not null
         group by pbc.rol_predio) t
            on t.rol = p.rol  
           set p.cod_ah = t.cod_ah
     where p.id_simulacion = p_id_simulacion
       and p.cod_ah is null;
    */

    truncate table tmp_predio_ah;
    
    insert into tmp_predio_ah(rol, cod_ah)
    select pbc.rol_predio rol,
           min(bc.cod_ah) cod_ah
      from sim_predio bc
      join sim_participacion_bien_comun pbc
            on pbc.id_simulacion = p_id_simulacion
           and pbc.rol_bien_comun = bc.rol
     where bc.id_simulacion = p_id_simulacion
       and bc.tipo = 'BC'
       and bc.cod_ah is not null
     group by pbc.rol_predio;
        
    update sim_predio p
      join tmp_predio_ah t on t.rol = p.rol  
       set p.cod_ah = t.cod_ah
     where p.id_simulacion = p_id_simulacion
       and p.cod_ah is null;
      
    insert into log(texto) values(concat('update cod_ah de copropiedades finalizado'));
    commit;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'completa_info_predios() finalizado');
    commit;
end;
//

delimiter ;
