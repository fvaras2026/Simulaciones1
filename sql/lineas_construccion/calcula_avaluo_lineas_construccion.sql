delimiter ;
drop procedure if exists calcula_avaluo_lineas_construccion;

delimiter //
create procedure calcula_avaluo_lineas_construccion(
    p_id_simulacion int
) modifies sql data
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

    call calcula_factor_comercial(         p_id_simulacion);
    call calcula_factor_comunal(           p_id_simulacion);
    call calcula_factor_condicion_especial(p_id_simulacion);
    call calcula_factor_depreciacion(      p_id_simulacion);

    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      join simulacion sim
            on sim.id = p_id_simulacion
           
      join calidad cal
            on cal.id_simulacion = p_id_simulacion
           and cal.cod_clase = lin.cod_clase
           and cal.calidad = lin.calidad

       set lin.valor_unitario = round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) * sim.ipc_desde_creacion)

     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo = 'CO';
       and lin.tipo_construccion = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'update sim_linea.valor_unitario finalizado');
    commit;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_lineas_construccion() finalizado');
    commit;
end;
//

delimiter ;
