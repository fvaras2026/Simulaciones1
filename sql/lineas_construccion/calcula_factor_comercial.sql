delimiter ;
drop procedure if exists calcula_factor_comercial;

delimiter //
create procedure calcula_factor_comercial(
    p_id_simulacion int
) modifies sql data
begin
    -- Registra factores comerciales, SIM_LINEA.FACTOR_GUIA_COMERCIAL (default 1) y SIM_LINEA.FACTOR_CORRECTOR_COMERCIAL (default 1)
    -- SIM_LINEA.FACTOR_GUIA_COMERCIAL = FACTOR_COMERCIAL.FACTOR_GUIA, para líneas con match (comuna, manzana, predio, linea)
    -- SIM_LINEA.FACTOR_CORRECTOR_COMERCIAL = FACTOR_COMERCIAL.FACTOR_CORRECTOR, para lineas con match (comuna, manzana, predio, linea)

    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      left join factor_comercial fco_lin -- factores comerciales configurados a nivel de linea
            on fco_lin.id_simulacion = p_id_simulacion
           and fco_lin.rol = pre.rol_actual
           and fco_lin.num_linea = lin.num_linea
      left join factor_comercial fco_pre -- factores comerciales configurados a nivel de predio
            on fco_pre.id_simulacion = p_id_simulacion
           and fco_pre.rol = pre.rol_actual
           and fco_pre.num_linea is null
      left join factor_comercial fco_man -- factores comerciales configurados a nivel de manzana
            on fco_man.id_simulacion = p_id_simulacion
           and fco_man._cod_comuna = pre.cod_comuna_actual
           and fco_man._manzana = pre.manzana_actual
           and fco_man._rol = '_' -- rol is null
           and fco_man._num_linea = -1 -- num_linea is null
      left join factor_comercial fco_com -- factores comerciales configurados a nivel de comuna
            on fco_com.id_simulacion = p_id_simulacion
           and fco_com._cod_comuna = pre.cod_comuna_actual
           and fco_com._manzana = '_' -- manzana is null
           and fco_com._rol = '_' -- rol is null
           and fco_com._num_linea = -1 -- num_linea is null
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
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo = 'CO'
       and lin.tipo_construccion = 1
       and (fco_lin.id_simulacion is not null or
            fco_pre.id_simulacion is not null or
            fco_man.id_simulacion is not null or
            fco_com.id_simulacion is not null);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_comercial() finalizado');
    commit;
end;
//

delimiter ;
