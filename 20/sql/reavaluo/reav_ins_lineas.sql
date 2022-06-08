-- reav_ins_lineas: insert lineas (simulacion reavaluo)

use avaluo20;

delimiter ;
drop procedure if exists reav_ins_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_lineas(
    p_id_simulacion int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_lineas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_lineas');

    insert into linea(
           id_simulacion,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           tipo,
           num_linea,
           ano_construccion,
           -- cod_ah,               -- TODO: al parecer se calcula, si es asi eliminar de aca
           -- superficie_maxima_ah, -- TODO: al parecer se calcula, si es asi eliminar de aca
           cod_destino,
           cod_destino_predio,           
           cod_clase_catastro,
           calidad_catastro,
           superficie,
           numero_piso,
           frente,
           cod_excepcion_catastro,
           factor_excepcion_catastro,
           cod_condicion,
           factor_otros_calc)
    select p_id_simulacion,
           l.eac_base,
           l.rol,
           l.cod_comuna,
           l.manzana,
           l.num_predio,
           l.tipo,
           l.num_linea,
           l.ano_construccion,
           l.cod_destino,
           l.cod_destino_predio,
           l.cod_clase,
           l.calidad,
           l.superficie,
           l.numero_piso,
           l.frente,
           
           -- TOOD: revisar si es correcto tomar estos datos del catastro
           l.cod_excepcion,
           l.factor_excepcion,
           l.cod_condicion,
           l.factor_otros
      from simulacion r -- simulacion reavaluo
      join simulacion c -- simulacion catastro
            on c.simulacion = r.simulacion_catastro
           and c.origen = 'C' 
      join linea l
            on l.id_simulacion = c.id
           and l.cod_comuna_cnp = p_cod_comuna_cnp
     where r.id = p_id_simulacion;

    insert into avaluo20.log(id_simulacion, texto) 
    values(p_id_simulacion, concat('insert into avaluo20.linea realizado, comuna ', p_cod_comuna_cnp));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_lineas');
end;
//

delimiter ;
