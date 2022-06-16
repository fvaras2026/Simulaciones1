use avaluo20;

delimiter ;
drop procedure if exists registra_superficie_partes;

delimiter //
create 
-- definer = jnavarro 
procedure registra_superficie_partes(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'registra_superficie_partes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_superficie_partes');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_superficie_partes, update superficie_partes (tipo = ''RP'')');

    -- padre.superficie_partes = sum(parte.superficie)
    update predio p
      join (select pa.rol_padre rol,
                   sum(pa.superficie) superficie
			  from predio pa
             where pa.id_simulacion = p_id_simulacion
               and pa.cod_comuna = p_cod_comuna
             group by pa.rol_padre) t
            on t.rol = p.rol
	   set p.superficie_partes = t.superficie
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.tipo = 'RP';
    
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_superficie_partes, update superficie_partes (tipo = ''RP'')');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_superficie_partes, update superficie_partes (tipo = ''PA'')');

    -- parte.superficie_partes = padre.superficie_partes
    update predio pa
      join predio p
            on p.id_simulacion = p_id_simulacion
           and p.cod_comuna = p_cod_comuna
           and p.rol = pa.rol_padre
       set pa.superficie_partes = p.superficie_partes
     where pa.id_simulacion = p_id_simulacion
       and pa.tipo = 'PA';
    
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_superficie_partes, update superficie_partes (tipo = ''PA'')');
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_superficie_partes');
end;
//

delimiter ;
