delimiter ;
drop procedure if exists registra_datos_linea_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure registra_datos_linea_terreno(
    p_id_simulacion int
) modifies sql data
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

    -- se registra cod_ah y factor excepcional desde datos_linea_terreno
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      left join datos_linea_terreno dlt_lin -- configurado a nivel de predio
            on dlt_lin.id_simulacion = p_id_simulacion
           and dlt_lin.rol = pre.rol_actual
           and dlt_lin.num_linea = lin.num_linea
      left join datos_linea_terreno dlt_pre -- configurado a nivel de predio
            on dlt_pre.id_simulacion = p_id_simulacion
           and dlt_pre.rol = pre.rol_actual
           and dlt_pre.num_linea is null
      left join datos_linea_terreno dlt_man -- configurado a nivel de manzana
            on dlt_man.id_simulacion = p_id_simulacion
           and dlt_man._cod_comuna = pre.cod_comuna_actual -- se usa _cod_comuna, ..., para usar el indice de unique (id_simulacion, _cod_comuna, etc.)
           and dlt_man._manzana = pre.manzana_actual
           and dlt_man._rol = '_' -- rol is null
       set lin.cod_ah                      = coalesce(dlt_lin.cod_ah,
                                                      dlt_pre.cod_ah,
                                                      dlt_man.cod_ah),
           lin.cod_excepcion_particular    = coalesce(dlt_lin.cod_excepcion,
                                                      dlt_pre.cod_excepcion,
                                                      dlt_man.cod_excepcion),
           lin.factor_excepcion_particular = coalesce(dlt_lin.factor_excepcion, 
                                                      dlt_pre.factor_excepcion, 
                                                      dlt_man.factor_excepcion, 
                                                      1),
           lin.factor_guia_terreno         = coalesce(dlt_lin.factor_guia_terreno,
                                                      dlt_pre.factor_guia_terreno,
                                                      dlt_man.factor_guia_terreno, 
                                                      1)
     where lin.id_simulacion = p_id_simulacion
       and lin.tipo_terreno = 1
       and (dlt_lin.id_simulacion is not null or
            dlt_pre.id_simulacion is not null or
            dlt_man.id_simulacion is not null);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'registra_datos_linea_terreno() finalizado');
    commit;
end;
//

delimiter ;
