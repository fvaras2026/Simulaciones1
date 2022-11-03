use avaluo20;

delimiter ;
drop procedure if exists registra_datos_linea_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure registra_datos_linea_terreno(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Registra AH, factor caso excepcional, SIM_LINEA.COD_EXCEPCION, SIM_LINEA.FACTOR_EXCEPCION 
    -- (datos vienen de catastro) (default 1),
    -- y factor guia terreno, SIM_LINEA.FACTOR_GUIA_TERRENO (default 1)
    
    -- si COD_EXCEPCION in (19,20,25,26,27,28,29,30,31,32,33,34,35,36,37,38,55,56,57,58,59,60,61,62,63,66,67,68,69,70,74,81,82,83,84,91,92)
    --     COD_EXCEPCION = 99, FACTOR_EXCEPCION = 1
    -- la logica anterior se encuentra en la definicion de la tabla, 
    -- y aplica sobre cod_excepcion_catastro y factor_excepcion_catastro
    
    -- COD_EXCEPCION, FACTOR_EXCEPCION y FACTOR_GUIA_TERRENO se sobre-escriben desde 
    -- FACTOR_PREDIO_AH, con match (manzana,predio)

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'registra_datos_linea_terreno') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_datos_linea_terreno');

    -- se registra cod_ah y factor excepcional desde datos_linea_terreno
    update linea l
      left join datos_linea_terreno dlt_lin -- configurado a nivel de predio
            on dlt_lin.id_proceso = p_id_proceso
           and dlt_lin.rol = l.rol_actual
           and dlt_lin.num_linea = l.num_linea
      left join datos_linea_terreno dlt_pre -- configurado a nivel de predio
            on dlt_pre.id_proceso = p_id_proceso
           and dlt_pre.rol = l.rol_actual
           and dlt_pre.num_linea is null
      left join (
               select id_proceso,
                      _manzana,
                      min(cod_ah) cod_ah,
                      min(cod_excepcion) cod_excepcion,
                      min(factor_excepcion) factor_excepcion,
                      min(factor_guia_terreno) factor_guia_terreno
                 from datos_linea_terreno
                where _rol = '_' -- rol is null
                  and id_proceso = p_id_proceso
                  and _cod_comuna = p_cod_comuna -- se usa _cod_comuna, ..., para usar el indice (id_proceso, _cod_comuna, etc.)
				group by id_proceso, _manzana
               having count(*) = 1) dlt_man -- configurado a nivel de manzana,
                                            -- condicion de solo un default para la manzana
			on dlt_man._manzana = l.manzana

       set l.cod_ah                  = coalesce(dlt_lin.cod_ah,
                                                dlt_pre.cod_ah,
                                                dlt_man.cod_ah
                                                ),
           l.cod_excepcion_ext       = coalesce(dlt_lin.cod_excepcion,
                                                dlt_pre.cod_excepcion,
                                                dlt_man.cod_excepcion
                                                ),
           l.factor_excepcion_ext    = coalesce(dlt_lin.factor_excepcion, 
                                                dlt_pre.factor_excepcion, 
                                                dlt_man.factor_excepcion, 
                                                1),
           l.factor_guia_terreno_ext = coalesce(dlt_lin.factor_guia_terreno,
                                                dlt_pre.factor_guia_terreno,
                                                dlt_man.factor_guia_terreno, 
                                                1)
     where l.id_proceso = p_id_proceso
       and l.cod_comuna = p_cod_comuna
       and l.tipo_terreno = 1
       and (dlt_lin.id_proceso is not null or
            dlt_pre.id_proceso is not null or
            dlt_man.id_proceso is not null
            );

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_datos_linea_terreno');
end;
//

delimiter ;
