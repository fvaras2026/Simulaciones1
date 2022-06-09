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
    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_partes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_partes');

    update predio pre
      join (select p.rol_padre,
                   sum(coalesce(p.avaluo_total, 0)) avaluo_partes
              from predio p
             where p.id_simulacion = p_id_simulacion
               and p.tipo = 'PA'
             group by p.rol_padre) par
            on pre.id_simulacion = p_id_simulacion and
               pre.rol = par.rol_padre
       set pre.avaluo_partes = par.avaluo_partes
     where pre.id_simulacion = p_id_simulacion
       and pre.cod_comuna = p_cod_comuna
       and pre.tipo = 'RP';

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_partes');
end;
//

delimiter ;
