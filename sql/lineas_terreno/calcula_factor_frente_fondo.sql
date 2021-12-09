delimiter ;
drop procedure if exists calcula_factor_frente_fondo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_frente_fondo(
    p_id_simulacion int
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
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
           and pre.tipo not in ('BC', 'CO', 'PA', 'RP')

      join factor_frente_fondo fff
            on fff.id_simulacion = p_id_simulacion
           and fff.inicio_cuo <= lin.cuoc_frente_fondo
           and (lin.cuoc_frente_fondo < fff.fin_cuo or fff.fin_cuo is null) 

      left join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah

      -- otras lineas de terreno, para verificar que no haya
      left join sim_linea lin2
            on lin2.id_simulacion = p_id_simulacion
           and lin2.rol = lin.rol
           -- and lin2.tipo in ('TA', 'TN')
           and lin2.tipo_terreno = 1
           and lin2.num_linea != lin.num_linea

       set lin.factor_frente_fondo = fff.factor

     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo in ('TA', 'TN')
       and lin.tipo_terreno = 1
       and lin.frente > 0
       -- se verifica que superficie del predio no sobrepase el doble 
       -- de la superficie maxima definida para el area homogenea
       and (aho.id_simulacion is null or pre.superficie <= 2 * aho.superficie_maxima)
       -- se verifica que predio tenga solo una linea de terreno
       and lin2.id_simulacion is null;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_frente_fondo() finalizado');
    commit;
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
