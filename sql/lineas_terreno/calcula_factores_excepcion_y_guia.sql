delimiter ;
drop procedure if exists calcula_factores_excepcion_y_guia;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factores_excepcion_y_guia(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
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

    -- se registra el factor excepcional desde factor_predio_ah
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      left join factor_predio_ah fpa_pre -- factor excepcional configurado a nivel de predio
            on fpa_pre.eac = p_eac
           and fpa_pre.simulacion = p_simulacion
           and fpa_pre.rol = pre.rol
      left join factor_predio_ah fpa_man -- factor excepcional configurado a nivel de manzana
            on fpa_man.eac = p_eac
           and fpa_man.simulacion = p_simulacion
           and fpa_man.cod_comuna = pre.cod_comuna
           and fpa_man.cod_ah = lin.cod_ah
           and fpa_man.manzana = pre.manzana
           and fpa_man.rol is null
      left join factor_predio_ah fpa_arh -- factor excepcional configurado a nivel de area homogenea
            on fpa_arh.eac = p_eac
           and fpa_arh.simulacion = p_simulacion
           and fpa_arh.cod_comuna = pre.cod_comuna
           and fpa_arh.cod_ah = lin.cod_ah
           and fpa_arh.manzana is null
           and fpa_arh.rol is null
      left join factor_predio_ah fpa_com -- factor excepcional configurado a nivel de comuna
            on fpa_com.eac = p_eac
           and fpa_com.simulacion = p_simulacion
           and fpa_com.cod_comuna = pre.cod_comuna
           and fpa_com.cod_ah is null
           and fpa_com.manzana is null
           and fpa_com.rol is null
       set lin.cod_excepcion_particular    = coalesce(fpa_pre.cod_excepcion,
                                                      fpa_man.cod_excepcion,
                                                      fpa_arh.cod_excepcion,
                                                      fpa_com.cod_excepcion),
           lin.factor_excepcion_particular = coalesce(fpa_pre.factor_excepcion, 
                                                      fpa_man.factor_excepcion, 
                                                      fpa_arh.factor_excepcion, 
                                                      fpa_com.factor_excepcion, 
                                                      1),
           lin.factor_guia_terreno         = coalesce(fpa_pre.factor_guia_terreno, 
                                                      fpa_man.factor_guia_terreno, 
                                                      fpa_arh.factor_guia_terreno, 
                                                      fpa_com.factor_guia_terreno, 
                                                      1)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN')
       and (fpa_pre.eac is not null or
            fpa_man.eac is not null or
            fpa_arh.eac is not null or
            fpa_com.eac is not null);
end;
//

delimiter ;
