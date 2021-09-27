delimiter ;
drop procedure if exists calcula_factor_comercial;

delimiter //
create procedure calcula_factor_comercial(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Registra factores comerciales, SIM_LINEA.FACTOR_GUIA_COMERCIAL (default 1) y SIM_LINEA.FACTOR_CORRECTOR_COMERCIAL (default 1)
    -- SIM_LINEA.FACTOR_GUIA_COMERCIAL = FACTOR_COMERCIAL.FACTOR_GUIA, para líneas con match (comuna, manzana, predio, linea)
    -- SIM_LINEA.FACTOR_CORRECTOR_COMERCIAL = FACTOR_COMERCIAL.FACTOR_CORRECTOR, para lineas con match (comuna, manzana, predio, linea)

    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      left join factor_comercial fco_lin -- factores comerciales configurados a nivel de linea
            on fco_lin.eac = p_eac
           and fco_lin.simulacion = p_simulacion
           and fco_lin.rol = pre.rol
           and fco_lin.num_linea = lin.num_linea
      left join factor_comercial fco_pre -- factores comerciales configurados a nivel de predio
            on fco_pre.eac = p_eac
           and fco_pre.simulacion = p_simulacion
           and fco_pre.rol = pre.rol
           and fco_pre.num_linea is null
      left join factor_comercial fco_man -- factores comerciales configurados a nivel de manzana
            on fco_man.eac = p_eac
           and fco_man.simulacion = p_simulacion
           and fco_man.cod_comuna = pre.cod_comuna
           and fco_man.manzana = pre.manzana
           and fco_man.rol is null
           and fco_man.num_linea is null
      left join factor_comercial fco_com -- factores comerciales configurados a nivel de comuna
            on fco_com.eac = p_eac
           and fco_com.simulacion = p_simulacion
           and fco_com.cod_comuna = pre.cod_comuna
           and fco_com.manzana is null
           and fco_com.rol is null
           and fco_com.num_linea is null
       set lin.factor_guia_comercial      = coalesce(fco_lin.factor_guia, 
                                                     fco_pre.factor_guia, 
                                                     fco_man.factor_guia, 
                                                     fco_com.factor_guia,
                                                     1),
           lin.factor_corrector_comercial = coalesce(fco_lin.factor_corrector, 
                                                     fco_pre.factor_corrector, 
                                                     fco_man.factor_corrector, 
                                                     fco_com.factor_corrector,
                                                     1)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO'
       and (fco_lin.eac is not null or
            fco_pre.eac is not null or
            fco_man.eac is not null or
            fco_com.eac is not null);
end;
//

delimiter ;
