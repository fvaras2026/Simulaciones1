delimiter ;
drop procedure if exists reavaluo.calcula_avaluo_lineas_construccion;
drop procedure if exists reavaluo.calcula_valor_unitario_construccion;
drop procedure if exists reavaluo.calcula_valor_unitario_construccion_pais;

delimiter //
create procedure reavaluo.calcula_avaluo_lineas_construccion(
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

    call reavaluo.calcula_factor_comercial(         p_id_simulacion);
    call reavaluo.calcula_factor_comunal(           p_id_simulacion);
    call reavaluo.calcula_factor_condicion_especial(p_id_simulacion);
    call reavaluo.calcula_factor_depreciacion(      p_id_simulacion);

    update reavaluo.sim_linea lin
      join reavaluo.sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      join reavaluo.simulacion sim
            on sim.id = p_id_simulacion
           
      join reavaluo.calidad cal
            on cal.id_simulacion = p_id_simulacion
           and cal.cod_clase = lin.cod_clase
           and cal.calidad = lin.calidad

       set lin.valor_unitario = round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) * sim.ipc_desde_creacion)

     where lin.id_simulacion = p_id_simulacion
       and lin.tipo_construccion = 1;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'update sim_linea.valor_unitario finalizado');
    commit;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_lineas_construccion() finalizado');
    commit;
end;
//

-- programado el 22/04/2024, para completar simulacion y revisar
-- (no es usado por proceso general)
-- definer = jnavarro 
create procedure reavaluo.calcula_valor_unitario_construccion_pais(
    p_id_simulacion int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from reavaluo.nombre_comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call reavaluo.calcula_valor_unitario_construccion(p_id_simulacion, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create procedure reavaluo.calcula_valor_unitario_construccion(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
begin
    update reavaluo.sim_linea lin
      join reavaluo.sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
           and pre.cod_comuna_actual = p_cod_comuna
      join reavaluo.simulacion sim
            on sim.id = p_id_simulacion           
      join reavaluo.calidad cal
            on cal.id_simulacion = p_id_simulacion
           and cal.cod_clase = lin.cod_clase
           and cal.calidad = lin.calidad
       set lin.valor_unitario = round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) * sim.ipc_desde_creacion)
     where lin.id_simulacion = p_id_simulacion
       and lin.tipo_construccion = 1;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, concat('update sim_linea.valor_unitario finalizado, sim=',
                                                                                  cast(p_id_simulacion as char),
                                                                                  ', comuna=',
                                                                                  p_cod_comuna));
end;
//

delimiter ;
