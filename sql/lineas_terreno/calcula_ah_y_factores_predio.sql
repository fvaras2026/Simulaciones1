delimiter ;
drop procedure if exists calcula_ah_y_factores_predio;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_ah_y_factores_predio(
    p_id_simulacion int
) modifies sql data
begin
    -- Calcula factor caso excepcional, SIM_LINEA.COD_EXCEPCION, SIM_LINEA.FACTOR_EXCEPCION 
    -- (datos vienen de catastro) (default 1),
    -- y factor guia terreno, SIM_LINEA.FACTOR_GUIA_TERRENO (default 1)
    
    -- si COD_EXCEPCION in (19,20,25,26,27,28,29,30,31,32,33,34,35,36,37,38,55,56,57,58,59,60,61,62,63,66,67,68,69,70,74,81,82,83,84,91,92)
    --     COD_EXCEPCION = 99, FACTOR_EXCEPCION = 1
    -- la logica anterior se encuentra en la definicion de la tabla, 
    -- y aplica sobre cod_excepcion_catastro y factor_excepcion_catastro
    
    -- COD_EXCEPCION, FACTOR_EXCEPCION y FACTOR_GUIA_TERRENO se sobre-escriben desde 
    -- FACTOR_PREDIO_AH, con match (comuna,manzana,predio,ah)

    -- se registra cod_ah y factor excepcional desde factor_predio_ah
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      left join factor_predio_ah fpa_pre -- factor excepcional configurado a nivel de predio
            on fpa_pre.id_simulacion = p_id_simulacion
           and fpa_pre.rol = pre.rol_actual
      left join factor_predio_ah fpa_man -- factor excepcional configurado a nivel de manzana
            on fpa_man.id_simulacion = p_id_simulacion
           and fpa_man._cod_comuna = pre.cod_comuna_actual -- se usa _cod_comuna, ..., para usar el indice de unique (id_simulacion, _cod_comuna, etc.)
           and fpa_man._cod_ah = lin.cod_ah
           and fpa_man._manzana = pre.manzana_actual
           and fpa_man._rol = '_' -- rol is null
      /*
      left join factor_predio_ah fpa_arh -- factor excepcional configurado a nivel de area homogenea
            on fpa_arh.id_simulacion = p_id_simulacion
           and fpa_arh._cod_comuna = pre.cod_comuna
           and fpa_arh._cod_ah = lin.cod_ah
           and fpa_arh._manzana = '_' -- manzana is null
           and fpa_arh._rol = '_' -- rol is null
      */
      
      -- podria eliminarse el join a comunas, en caso que se justificara por desempeno,
      -- no parece estar usandose (parece que el caso mas general es por AH)
      left join factor_predio_ah fpa_com -- factor excepcional configurado a nivel de comuna
            on fpa_com.id_simulacion = p_id_simulacion
           and fpa_com._cod_comuna = pre.cod_comuna_actual
           and fpa_com._cod_ah = '_' -- cod_ah is null
           and fpa_com._manzana = '_' -- manzana is null
           and fpa_com._rol = '_' -- rol is null

       set lin.cod_ah                      = coalesce(fpa_pre.cod_ah,
                                                      fpa_man.cod_ah,
                                                      -- fpa_arh.cod_ah,
                                                      fpa_com.cod_ah),
           lin.cod_excepcion_particular    = coalesce(fpa_pre.cod_excepcion,
                                                      fpa_man.cod_excepcion,
                                                      -- fpa_arh.cod_excepcion,
                                                      fpa_com.cod_excepcion),
           lin.factor_excepcion_particular = coalesce(fpa_pre.factor_excepcion, 
                                                      fpa_man.factor_excepcion, 
                                                      -- fpa_arh.factor_excepcion, 
                                                      fpa_com.factor_excepcion, 
                                                      1),
           lin.factor_guia_terreno         = coalesce(fpa_pre.factor_guia_terreno, 
                                                      fpa_man.factor_guia_terreno, 
                                                      -- fpa_arh.factor_guia_terreno, 
                                                      fpa_com.factor_guia_terreno, 
                                                      1)
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo in ('TA', 'TN')
       and lin.tipo_terreno = 1
       and (fpa_pre.id_simulacion is not null or
            fpa_man.id_simulacion is not null or
            -- fpa_arh.id_simulacion is not null or
            fpa_com.id_simulacion is not null);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_ah_y_factores_predio() finalizado');
    commit;
end;
//

delimiter ;
