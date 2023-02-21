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
           cod_ah,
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
           factor_otros_calc,
           factor_guia_terreno_calc,
           factor_guia_comercial_calc,
           factor_corrector_comercial_calc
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
           case when p_usa_datos_catastro = 1 then l.cod_ah else null end,
           l.cod_destino,
           l.cod_destino_predio,
           l.cod_clase,
           l.calidad,
           l.superficie,
           l.numero_piso,
           coalesce(f.frente, l.frente),
           case when p_usa_datos_catastro = 1 then l.cod_excepcion_catastro else null end,
           case when p_usa_datos_catastro = 1
                 and l.cod_excepcion_catastro = '00'
                then 1
                when p_usa_datos_catastro = 1
                then l.factor_excepcion_catastro 
                else null
           end,
           l.cod_condicion,
           l.factor_otros,
           case when p_usa_datos_catastro = 1 then l.factor_guia_terreno else null end,
           case when p_usa_datos_catastro = 1 then l.factor_guia_comercial else null end,
           case when p_usa_datos_catastro = 1 then l.factor_corrector_comercial else null end

      from proceso r -- simulacion reavaluo
      join proceso c -- catastro
            on c.id = r.id_catastro
      join predio p
            on p.id_proceso = r.id
           and p.cod_comuna = p_cod_comuna
      join linea l
            on l.id_proceso = c.id
           and l.rol = p.rol
      left join frente f
            on f.id_proceso = r.id
           and f.rol = p.rol_actual
           and l.tipo_terreno = 1
           and f.num_linea = l.num_linea
     where r.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_lineas');
end;
//

delimiter ;
