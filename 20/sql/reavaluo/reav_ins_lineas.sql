-- reav_ins_lineas: insert lineas (simulacion reavaluo)

use avaluo20;

delimiter ;
drop procedure if exists reav_ins_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_lineas(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reav_ins_lineas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_lineas');

    insert into linea(
           id_proceso,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           tipo,
           num_linea,
           ano_construccion,
           -- cod_ah,               -- TODO: agregar, en funcion de parametro hereda_datos_catastro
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
           factor_otros_calc
           -- factor_guia_terreno_calc -- TODO: agregar, en funcion de parametro hereda_datos_catastro
           )
    select p_id_proceso,
           l.eac_base,
           l.rol,
           l.cod_comuna,
           l.manzana,
           l.num_predio,
           l.tipo,
           l.num_linea,
           l.ano_construccion,
           -- l.cod_ah,             -- TODO: agregar, en funcion de parametro hereda_datos_catastro
           l.cod_destino,
           l.cod_destino_predio,
           l.cod_clase,
           l.calidad,
           l.superficie,
           l.numero_piso,
           l.frente,
           
           -- TODO: revisar si es correcto tomar estos datos del catastro
           l.cod_excepcion_catastro,
           case when l.cod_excepcion_catastro = '00' and l.factor_excepcion_catastro = 0 
                then 1 
                else l.factor_excepcion_catastro 
           end,
           l.cod_condicion,
           l.factor_otros
           
           -- l.factor_guia_terreno -- TODO: agregar, en funcion de parametro hereda_datos_catastro
      from proceso r -- simulacion reavaluo
      join proceso c -- catastro
            on c.id = r.id_catastro
      join predio p
            on p.id_proceso = r.id
           and p.cod_comuna = p_cod_comuna
      join linea l
            on l.id_proceso = c.id
           and l.rol = p.rol
     where r.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_lineas');
end;
//

delimiter ;
