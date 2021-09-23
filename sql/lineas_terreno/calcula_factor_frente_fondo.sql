delimiter ;
drop procedure if exists calcula_factor_frente_fondo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_frente_fondo(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor corrector frente/fondo, SIM_LINEA.FACTOR_FRENTE_FONDO (default 1)
    -- si:
    --     SIM_PREDIO.TIPO not in ('BC' (bien comun), 'CO' (copropiedad), 'PA' (parte de un terreno compuesto))
    --     and predio con solo una linea de terreno
    --     and SIM_PREDIO.SUPERFICIE <= 2 * COMUNA_AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --     and SIM_LINEA.FRENTE > 0
    -- entonces:
    --     SIM_LINEA.FONDO = int(SUPERFICIE / FRENTE)
    --     SIM_LINEA.CUOC_FRENTE_FONDO = FRENTE / FONDO
    --     SIM_LINEA.FACTOR_FRENTE_FONDO = FACTOR_FRENTE_FONDO.FACTOR,
    --                       donde FACTOR_FRENTE_FONDO.INICIO_CUO <= CUOC_FRENTE_FONDO < FACTOR_FRENTE_FONDO.FIN_CUO)

    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
           and pre.tipo not in ('BC', 'CO', 'PA')
      join factor_frente_fondo fff
            on fff.eac = p_eac
           and fff.simulacion = p_simulacion
           and fff.inicio_cuo <= lin.cuoc_frente_fondo
           and (lin.cuoc_frente_fondo < fff.fin_cuo or fff.fin_cuo is null) 

      left join area_homogenea aho
            on aho.eac = p_eac
           and aho.simulacion = p_simulacion
           and aho.cod_comuna = pre.cod_comuna
           and aho.cod_ah = lin.cod_ah

      -- otras lineas de terreno, para verificar que no haya
      left join sim_linea lin2
            on lin2.eac = p_eac
           and lin2.simulacion = p_simulacion
           and lin2.rol = lin.rol
           and lin2.tipo in ('TA', 'TN')
           and lin2.num_linea != lin.num_linea

       set lin.factor_frente_fondo = fff.factor

     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN')
       and lin.frente > 0
       -- se verifica que superficie del predio no sobrepase el doble 
       -- de la superficie maxima definida para el area homogenea
       and (aho.eac is null or pre.superficie <= 2 * aho.superficie_maxima)
       -- se verifica que predio tenga solo una linea de terreno
       and lin2.eac is null;
end;
//

delimiter ;

/*
prueba:
    call calcula_factor_frente_fondo('14', 0);
    select *
      from sim_linea
	 where eac = '14'
       and simulacion = 0;
*/
