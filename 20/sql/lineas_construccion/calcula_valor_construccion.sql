use avaluo20;

delimiter ;
drop procedure if exists calcula_valor_construccion;

delimiter //
create procedure calcula_valor_construccion(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula avaluo de linea (de construccion), SIM_LINEA.AVALUO
    --   SIM_LINEA.VALOR_UNITARIO = CALIDAD.VALOR_UF 
    --                            * SIMULACION.FACTOR_LINEA_CONSTRUCCION 
    --                            * SIMULACION.UF
    --   SIM_LINEA.AVALUO = SUPERFICIE 
    --                    * VALOR_UNITARIO 
    --                    * FACTOR_DEPRECIACION 
    --                    * FACTOR_GUIA_COMERCIAL 
    --                    * FACTOR_CORRECTOR_COMERCIAL 
    --                    * FACTOR_COMUNAL 
    --                    * FACTOR_CONDICION 
    --                    * FACTOR_OTROS
    --   SIM_LINEA.AVALUO es una columna calculada

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_valor_construccion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_valor_construccion');

    update linea lin
      join proceso sim
            on sim.id = p_id_proceso
      join eac
            on eac.eac = sim.eac        
      left join calidad cal
            on cal.id_proceso = p_id_proceso
           and cal.cod_clase = lin.cod_clase
           and cal.calidad = lin.calidad
      left join calidad_pesos calp
            on calp.id_proceso = p_id_proceso
           and calp.eac = sim.eac 
           and calp.semestre = eac.moneda
           and calp.cod_clase = lin.cod_clase
           and calp.calidad = lin.calidad
      -- actualizacion valor UF a moneda EAC
      left join cambio_moneda cam
            on cam.moneda1 = sim.semestre_uf
           and cam.moneda2 = eac.moneda
      left join cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = eac.moneda
           and camd.moneda2 = sim.semestre_uf
       set lin.valor_unitario = 
           case when sim.moneda_construccion = '$' then
                    round(calp.valor_pesos * sim.factor_linea_construccion)
                when camd.factor_actualizacion is not null then
                    -- ajuste hacia atras
                    round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) 
                          / camd.factor_actualizacion)
                else 
                    -- ajuste hacia adelante
                    round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) 
                          * coalesce(cam.factor_actualizacion, 1)) 
           end
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_valor_construccion');
end;
//

delimiter ;
