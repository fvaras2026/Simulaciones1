use avaluo20;

delimiter ;
drop procedure if exists calcula_valor_construccion;

delimiter //
create procedure calcula_valor_construccion(
    p_id_simulacion int,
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

    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_valor_construccion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_valor_construccion');

    update linea lin
      join simulacion sim
            on sim.id = p_id_simulacion           
      join calidad cal
            on cal.id_simulacion = p_id_simulacion
           and cal.cod_clase = lin.cod_clase
           and cal.calidad = lin.calidad
       set lin.valor_unitario = round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) * sim.ipc_desde_creacion)
     where lin.id_simulacion = p_id_simulacion
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, concat('calcula_valor_construccion() finalizado, comuna ', p_cod_comuna));
    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_valor_construccion');
end;
//

delimiter ;
