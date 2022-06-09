use avaluo20;

delimiter ;
drop function  if exists avaluo_bienes_comunes;
drop procedure if exists calcula_avaluo_bienes_comunes;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_bienes_comunes(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_bienes_comunes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_bienes_comunes');

    -- se calcula avaluo de bienes comunes
    update predio pre
      join (select pp.rol,
                   sum(coalesce(b.avaluo_total, 0) * c.factor_prorrateo) avaluo_bienes_comunes
              from predio pp
              join bien_comun c
                    on c.id_simulacion = p_id_simulacion
                   and c.rol_predio = pp.rol 
              join predio b
                    on b.id_simulacion = p_id_simulacion
                   and b.rol = c.rol_bien_comun
                   and b.tipo = 'BC'
             where pp.id_simulacion = p_id_simulacion
               and pp.cod_comuna = p_cod_comuna
             group by pp.rol) bco
            on pre.id_simulacion = p_id_simulacion and
               pre.rol = bco.rol
       set pre.avaluo_bienes_comunes = bco.avaluo_bienes_comunes
     where pre.id_simulacion = p_id_simulacion
       and pre.cod_comuna = p_cod_comuna
       and pre.tiene_bien_comun = 1
       and pre.tipo != 'BC'; -- para evitar errores en catastro (un bien comun no tiene bienes comunes)

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_avaluo_bienes_comunes');
end;
//

create 
-- definer = jnavarro 
function avaluo_bienes_comunes(
    p_rol varchar(15),
    p_id_simulacion int
) returns decimal(5,2) deterministic
begin
    declare l_avaluo decimal(20,0);

    select sum(coalesce(b.avaluo_total, 0) * c.factor_prorrateo)
      into l_avaluo
      from predio p
      join bien_comun c
            on c.id_simulacion = p_id_simulacion
           and c.rol_predio = p_rol
      join predio b
            on b.id_simulacion = p_id_simulacion
           and b.rol = c.rol_bien_comun
           and b.tipo = 'BC'
     where p.id_simulacion = p_id_simulacion
       and p.rol = p_rol
       and p.tiene_bien_comun = 1
       and p.tipo != 'BC'; -- para evitar errores en catastro (un bien comun no tiene bienes comunes)

    return l_avaluo;
end;
//

delimiter ;
