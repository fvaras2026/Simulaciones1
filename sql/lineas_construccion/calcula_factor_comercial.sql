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

    -- registra factores comerciales configurados a nivel de comuna
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_comercial fco
            on fco.eac = p_eac
           and fco.simulacion = p_simulacion
           and fco.cod_comuna = pre.cod_comuna
           and fco.manzana is null
           and fco.rol is null
           and fco.num_linea is null
       set lin.factor_guia_comercial = fco.factor_guia,
           lin.factor_corrector_comercial = fco.factor_corrector
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

    -- registra factores comerciales configurados a nivel de manzana
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_comercial fco
            on fco.eac = p_eac
           and fco.simulacion = p_simulacion
           and fco.cod_comuna = pre.cod_comuna
           and fco.manzana = pre.manzana
           and fco.rol is null
           and fco.num_linea is null
       set lin.factor_guia_comercial = coalesce(fco.factor_guia, lin.factor_guia_comercial),
           lin.factor_corrector_comercial = coalesce(fco.factor_corrector, lin.factor_corrector_comercial)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

    -- registra factores comerciales configurados a nivel de rol
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_comercial fco
            on fco.eac = p_eac
           and fco.simulacion = p_simulacion
           and fco.rol = pre.rol
           and fco.num_linea is null
       set lin.factor_guia_comercial = coalesce(fco.factor_guia, lin.factor_guia_comercial),
           lin.factor_corrector_comercial = coalesce(fco.factor_corrector, lin.factor_corrector_comercial)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

    -- registra factores comerciales configurados a nivel de linea
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_comercial fco
            on fco.eac = p_eac
           and fco.simulacion = p_simulacion
           and fco.rol = pre.rol
           and fco.num_linea = lin.num_linea
       set lin.factor_guia_comercial = coalesce(fco.factor_guia, lin.factor_guia_comercial),
           lin.factor_corrector_comercial = coalesce(fco.factor_corrector, lin.factor_corrector_comercial)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';
end;
//

delimiter ;
