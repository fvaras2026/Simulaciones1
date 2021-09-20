delimiter ;
drop procedure if exists calcula_avaluo_lineas_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_lineas_terreno(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula avaluo de linea de terreno, AVALUO_LINEA.AVALUO:
    --   SIM_LINEA.VALOR_UNITARIO = COMUNA_AREA_HOMOGENEA.VALOR_UF * AREA_HOMOGENEA.FACTOR * SIMULACION.FACTOR_LINEA_TERRENO * SIMULACION.UF
    --   SIM_LINEA.AVALUO         = VALOR_UNITARIO * SUPERFICIE * FACTOR_GUIA_TERRENO * FACTOR_TERRENO
    
    call calcula_factor_altura(      p_eac, p_simulacion);
    call calcula_factor_excepcional( p_eac, p_simulacion);
    call calcula_factor_frente_fondo(p_eac, p_simulacion);
    call calcula_factor_guia_terreno(p_eac, p_simulacion);
    call calcula_factor_superficie(  p_eac, p_simulacion);

    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join simulacion sim
            on sim.eac = p_eac
           and sim.simulacion = p_simulacion
      join comuna_area_homogenea cah
            on cah.eac = p_eac
           and cah.simulacion = p_simulacion
           and cah.cod_comuna = pre.cod_comuna
           and (cah.cod_ah is null or cah.cod_ah = lin.cod_ah)
      left join area_homogenea aho
            on aho.eac = p_eac
           and aho.simulacion = p_simulacion
           and aho.cod_ah = lin.cod_ah
       set lin.valor_unitario_uf = cah.valor_uf,
           lin.factor_comuna_ah  = coalesce(aho.factor, 1),
           lin.valor_unitario    = cah.valor_uf * coalesce(aho.factor, 1) * sim.factor_linea_terreno * sim.uf
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_lineas_terreno('14', 0);
    select *
      from sim_linea
	 where eac = '14'
       and simulacion = 0;
*/
