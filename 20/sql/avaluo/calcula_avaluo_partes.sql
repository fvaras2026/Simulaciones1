use avaluo20;

delimiter ;
drop procedure if exists calcula_avaluo_partes;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_partes(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_partes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_partes');

    update predio pre
      join (select pp.rol,
                   sum(coalesce(p.avaluo_terreno, 0)) avaluo_terreno,
                   sum(coalesce(p.avaluo_construccion, 0)) avaluo_construccion,
                   sum(coalesce(p.avaluo_total, 0)) avaluo_total
              from predio pp
              join predio p
                    on p.id_proceso = p_id_proceso
                   and p.tipo = 'PA'
                   and p.rol_padre = pp.rol
             where pp.id_proceso = p_id_proceso
               and pp.cod_comuna = p_cod_comuna
             group by pp.rol) par
            on pre.id_proceso = p_id_proceso and
               pre.rol = par.rol
       set pre.avaluo_terreno_partes = par.avaluo_terreno,
           pre.avaluo_construccion_partes = par.avaluo_construccion,
           pre.avaluo_partes = par.avaluo_total
     where pre.id_proceso = p_id_proceso
       and pre.cod_comuna = p_cod_comuna
       and pre.tipo = 'RP';

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_partes');
end;
//

delimiter ;
