use avaluo30;

-- reav_ins_lineas: insert lineas (simulacion reavaluo)

delimiter ;
drop procedure if exists avaluo30.reav_ins_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_lineas(
    p_id_proceso int,
    p_cod_comuna varchar(5),
    p_usa_datos_catastro int
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reav_ins_lineas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_lineas');

    insert into linea_param(
           id_proceso,
           rol,
           cod_comuna,
           tipo,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno,
           frente
           )
    select r.id,
           l.rol,
           l.cod_comuna,
           l.tipo,
           l.num_linea,
           coalesce(dlt_lin.cod_ah, dlt_pre.cod_ah),
           coalesce(dlt_lin.cod_excepcion, dlt_pre.cod_excepcion),
           coalesce(dlt_lin.factor_excepcion, dlt_pre.factor_excepcion),
           coalesce(dlt_lin.factor_guia_terreno, dlt_pre.factor_guia_terreno),
           coalesce(f.frente, l.frente)
      from proceso r -- simulacion reavaluo
      join predio_param p
            on p.id_proceso = r.id
           and p.cod_comuna = p_cod_comuna
      join linea l
            on l.id_proceso = r.id_catastro
           and l.rol = p.rol
      left join frente f
            on f.id_proceso = r.id
           and f.rol = l.rol_actual
           and l.tipo_terreno = 1
           and f.num_linea = l.num_linea
      left join datos_linea_terreno dlt_lin -- configurado a nivel de linea
            on l.tipo_terreno = 1
           and dlt_lin.id_proceso = r.id
           and dlt_lin.rol = l.rol_actual
           and dlt_lin.num_linea = l.num_linea
      left join datos_linea_terreno dlt_pre -- configurado a nivel de predio
            on l.tipo_terreno = 1
           and dlt_pre.id_proceso = r.id
           and dlt_pre.rol = l.rol_actual
           and dlt_pre.num_linea is null
     where r.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_lineas');
end;
//

delimiter ;
