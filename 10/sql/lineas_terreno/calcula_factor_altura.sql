delimiter ;
drop procedure if exists calcula_factor_altura;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_altura(
    p_id_simulacion int
) modifies sql data
begin
    -- Calcula factor altura, SIM_LINEA.FACTOR_ALTURA (default 1)
    -- se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah),
    -- y SIM_PREDIO.PISO_MAXIMO between FACTOR_ALTURA.PISO_DESDE and FACTOR_ALTURA.PISO_HASTA

    -- Logica anterior: se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah)
    -- si (FACTOR_ALTURA.FACTOR < 1 and SIM_PREDIO.PISO_MAXIMO <= SIMULACION.PISO_REF) 
    -- or (FACTOR_ALTURA.FACTOR > 1 and SIM_PREDIO.PISO_MAXIMO > SIMULACION.PISO_REF)
    --     SIM_LINEA.FACTOR_ALTURA = FACTOR_ALTURA.FACTOR
    
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      left join factor_altura fal_aho -- factor de altura configurado a nivel de area homogenea
            on fal_aho.id_simulacion = p_id_simulacion
           and fal_aho.cod_comuna = pre.cod_comuna_actual
           and fal_aho.cod_ah = lin.cod_ah
           and fal_aho.piso_desde <= pre.piso_maximo 
           and (fal_aho.piso_hasta is null or pre.piso_maximo <= fal_aho.piso_hasta)
      /*  
      left join factor_altura fal_com -- factor de altura configurado a nivel de comuna
            on fal_com.id_simulacion = p_id_simulacion
           and fal_com.cod_comuna = pre.cod_comuna_actual
           and fal_com.cod_ah is null
           and fal_com.piso_desde <= pre.piso_maximo 
           and (fal_com.piso_hasta is null or pre.piso_maximo <= fal_com.piso_hasta)
       set lin.factor_altura = coalesce(fal_aho.factor, fal_com.factor)
       */
       set lin.factor_altura = fal_aho.factor
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo in ('TA', 'TN')
       and lin.tipo_terreno = 1
       and (fal_aho.id_simulacion is not null /* or
            fal_com.id_simulacion is not null */);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_altura() finalizado');
    commit;
end;
//

delimiter ;
