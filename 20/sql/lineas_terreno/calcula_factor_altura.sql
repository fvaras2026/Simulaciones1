use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_altura;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_altura(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula factor altura, SIM_LINEA.FACTOR_ALTURA (default 1)
    -- se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah),
    -- y SIM_PREDIO.PISO_MAXIMO between FACTOR_ALTURA.PISO_DESDE and FACTOR_ALTURA.PISO_HASTA

    -- Logica anterior: se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah)
    -- si (FACTOR_ALTURA.FACTOR < 1 and SIM_PREDIO.PISO_MAXIMO <= SIMULACION.PISO_REF) 
    -- or (FACTOR_ALTURA.FACTOR > 1 and SIM_PREDIO.PISO_MAXIMO > SIMULACION.PISO_REF)
    --     SIM_LINEA.FACTOR_ALTURA = FACTOR_ALTURA.FACTOR
    
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_altura') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_altura');

    -- TODO: ver como tratar casos con piso_maximo null:
    --       1. omitirlos en calculo de factor altura (es decir, factor altura = 1)
    --       2. asumir piso_maximo 0
    --       3. asumir piso_maximo 1
    --       4. error, piso_maximo debe estar definido
    --       por ahora, escojo (1)

    update linea lin
      join predio pre
            on pre.id_proceso = p_id_proceso
           and pre.rol = lin.rol
           -- TODO: verificar que esta sea la decision para predios sin piso maximo!
           and pre.piso_maximo is not null
      left join factor_altura fal_aho -- factor de altura configurado a nivel de area homogenea
            on fal_aho.id_proceso = p_id_proceso
           and fal_aho.cod_comuna = lin.cod_comuna
           and fal_aho.cod_ah = lin.cod_ah
           and fal_aho.piso_desde <= pre.piso_maximo 
           and (fal_aho.piso_hasta is null or pre.piso_maximo <= fal_aho.piso_hasta)
      /*  
      left join factor_altura fal_com -- factor de altura configurado a nivel de comuna
            on fal_com.id_proceso = p_id_proceso
           and fal_com.cod_comuna = pre.cod_comuna_actual
           and fal_com.cod_ah is null
           and fal_com.piso_desde <= pre.piso_maximo 
           and (fal_com.piso_hasta is null or pre.piso_maximo <= fal_com.piso_hasta)
       set lin.factor_altura = coalesce(fal_aho.factor, fal_com.factor)
       */
       set lin.factor_altura_calc = fal_aho.factor
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_terreno = 1
       and (fal_aho.id_proceso is not null /* or
            fal_com.id_proceso is not null */);

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_altura');
end;
//

delimiter ;
