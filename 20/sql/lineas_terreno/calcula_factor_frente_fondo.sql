use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_frente_fondo;
drop function if exists factor_frente_fondo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_frente_fondo(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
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

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_frente_fondo') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_frente_fondo');

    update linea lin
      join predio pre
            on pre.id_proceso = p_id_proceso
           and pre.rol = lin.rol
           and pre.tipo not in ('BC', 'PA', 'RP')
           and pre.tiene_bien_comun is null

      join factor_frente_fondo fff
            on fff.id_proceso = p_id_proceso
           and fff.inicio_cuo <= lin.cuoc_frente_fondo
           and (lin.cuoc_frente_fondo < fff.fin_cuo or fff.fin_cuo is null) 

      join area_homogenea aho
            on aho.id_proceso = p_id_proceso
           and aho.cod_comuna = pre.cod_comuna
           and aho.cod_ah = lin.cod_ah

      -- otras lineas de terreno, para verificar que no haya
      left join linea lin2
            on lin2.id_proceso = p_id_proceso
           and lin2.rol = lin.rol
           and lin2.tipo_terreno = 1
           and lin2.num_linea != lin.num_linea

       set lin.factor_frente_fondo_calc = fff.factor

     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_terreno = 1
       and lin.frente is not null
       -- and lin.frente > 0
       -- se verifica que superficie del predio no sobrepase el doble 
       -- de la superficie maxima definida para el area homogenea
       and pre.superficie <= 2 * aho.superficie_maxima
       -- se verifica que predio tenga solo una linea de terreno
       and lin2.id_proceso is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_frente_fondo');
end;
//

create 
-- definer = jnavarro 
function factor_frente_fondo(
    p_id_proceso int,
    p_rol varchar(15),
    p_linea int
) returns decimal(5,2) deterministic
begin
    declare l_factor decimal(5,2);

    select fff.factor
      into l_factor
      from linea lin
      join predio pre
            on pre.id_proceso = lin.id_proceso
           and pre.rol = lin.rol
           and pre.tipo not in ('BC', 'PA', 'RP')
           and pre.tiene_bien_comun is null

      join factor_frente_fondo fff
            on fff.id_proceso = lin.id_proceso
           and fff.inicio_cuo <= lin.cuoc_frente_fondo
           and (lin.cuoc_frente_fondo < fff.fin_cuo or fff.fin_cuo is null) 

      join area_homogenea aho
            on aho.id_proceso = lin.id_proceso
           and aho.cod_comuna = pre.cod_comuna
           and aho.cod_ah = lin.cod_ah

      -- otras lineas de terreno, para verificar que no haya
      left join linea lin2
            on lin2.id_proceso = lin.id_proceso
           and lin2.rol = lin.rol
           and lin2.tipo_terreno = 1
           and lin2.num_linea != lin.num_linea

     where lin.id_proceso = p_id_proceso
       and lin.rol = p_rol
       and lin.num_linea = p_linea
       and lin.tipo_terreno = 1
       and lin.frente is not null
       -- and lin.frente > 0
       -- se verifica que superficie del predio no sobrepase el doble 
       -- de la superficie maxima definida para el area homogenea
       and pre.superficie <= 2 * aho.superficie_maxima
       -- se verifica que predio tenga solo una linea de terreno
       and lin2.id_proceso is null;
    
    return l_factor;
end;
//

delimiter ;
