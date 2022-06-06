-- reav_ins_bienes_comunes: insert bienes comunes (simulacion reavaluo)

use avaluo20;

delimiter ;
drop procedure if exists reav_ins_bienes_comunes;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_bienes_comunes(
    p_id_simulacion int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_bienes_comunes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_bienes_comunes');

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
      join bien_comun bc
            on bc.id_simulacion = c.id
           and bc.cod_comuna_cnp_predio = p_cod_comuna_cnp
     where r.id = p_id_simulacion;

    insert into avaluo20.log(id_simulacion, texto) 
    values(p_id_simulacion, concat('insert into avaluo20.bien_comun realizado, comuna ', p_cod_comuna_cnp));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_bienes_comunes');
end;
//

delimiter ;
