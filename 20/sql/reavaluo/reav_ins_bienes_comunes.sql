-- reav_ins_bienes_comunes: insert bienes comunes (simulacion reavaluo)

use avaluo20;

delimiter ;
drop procedure if exists reav_ins_bienes_comunes;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_bienes_comunes(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'reav_ins_bienes_comunes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'reav_ins_bienes_comunes');

    insert into bien_comun(
           id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo)
    select p_id_simulacion,
           bc.rol_predio,
           bc.rol_bien_comun,
           bc.factor_prorrateo
      from simulacion r -- simulacion reavaluo
      join simulacion c -- simulacion catastro
            on c.simulacion = r.simulacion_catastro
           and c.origen = 'C' 
      join predio p
            on p.id_simulacion = r.id
           and p.cod_comuna = p_cod_comuna
      join bien_comun bc
            on bc.id_simulacion = c.id
           and bc.rol_predio = p.rol
     where r.id = p_id_simulacion;

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'reav_ins_bienes_comunes');
end;
//

delimiter ;
