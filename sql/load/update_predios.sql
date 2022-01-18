delimiter ;
drop procedure if exists update_predios;

delimiter //
create 
-- definer = jnavarro 
procedure update_predios(
    p_eac varchar(10)
)
modifies sql data
begin
    /*
    update predio_eac p
      join stg_predio s 
            on s.rol = p.rol
           and s.de_ind_es_bcm = 'S'
       set p.tipo = 'BC';

    update predio_eac p
       set p.tipo = 'BC'
     where p.eac = p_eac
       and p.tipo is null
       and exists (select 1
                     from participacion_bien_comun b
                    where b.eac = p_eac
                      and b.rol_bien_comun = p.rol);
    insert into log(texto) values('update predio_eac.tipo = ''BC'' realizado');
    commit;

    update predio_eac p
       set p.tipo = 'CO'
     where p.eac = p_eac
       and p.tipo is null
       and exists (select 1
                     from participacion_bien_comun b
                    where b.eac = p_eac
                      and b.rol_predio = p.rol);
    insert into log(texto) values('update predio_eac.tipo = ''CO'' realizado');
    commit;

    update predio_eac p
       set p.tipo = 'PA'
     where p.eac = p_eac
       and p.tipo is null
       and exists (select 1
                     from predio_compuesto c
                    where c.eac = p_eac
                      and c.rol_parte = p.rol);
    insert into log(texto) values('update predio_eac.tipo = ''PA'' realizado');
    commit;

    update predio_eac p
       set p.tipo = 'RP'
     where p.eac = p_eac
       and p.tipo is null
       and exists (select 1
                     from predio_compuesto c
                    where c.eac = p_eac
                      and c.rol_predio = p.rol);
    insert into log(texto) values('update predio_eac.tipo = ''RP'' realizado');
    commit;

    update predio_eac p
       set p.tipo = 'RI'
     where p.eac = p_eac
       and p.tipo is null;

    insert into log(texto) values('update predio_eac.tipo = ''RI'' realizado');
    commit;
    */

    -- para predios con superficie null
    update predio_eac p
       set p.superficie = (select sum(l.superficie)
                             from linea l
                            where l.eac = p_eac
                              and l.rol = p.rol
                              and l.tipo_terreno = 1)
     where p.eac = p_eac
       and p.superficie is null;
end;
//

delimiter ;
