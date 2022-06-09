use avaluo20;

delimiter ;
drop procedure if exists calcula_avaluo_partes;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_partes(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_partes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_partes');

    update predio pre
      join (select pp.rol,
                   sum(coalesce(p.avaluo_total, 0)) avaluo_partes
              from predio pp
              join predio p
                    on p.id_simulacion = p_id_simulacion
                   and p.tipo = 'PA'
                   and p.rol_padre = pp.rol
             where pp.id_simulacion = p_id_simulacion
               and pp.cod_comuna = p_cod_comuna
             group by pp.rol) par
            on pre.id_simulacion = p_id_simulacion and
               pre.rol = par.rol
       set pre.avaluo_partes = par.avaluo_partes
     where pre.id_simulacion = p_id_simulacion
       and pre.cod_comuna = p_cod_comuna
       and pre.tipo = 'RP';

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_partes');
end;
//

delimiter ;
