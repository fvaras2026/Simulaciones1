delimiter ;
drop procedure if exists reavaluo.calcula_avaluo_exento;

delimiter //
create 
-- definer = jnavarro 
procedure reavaluo.calcula_avaluo_exento(
    p_id_simulacion int
) modifies sql data
begin
    -- Calculo de monto exento y avaluo afecto, SIM_PREDIO.AVALUO_EXENTO y SIM_PREDIO.AVALUO_AFECTO 
    -- (se calcula primero para partes) (se omiten bienes comunes)
    --   Para predios en comunas en TASA_COMUNA, con tasa = 0
    --     SIM_PREDIO.AVALUO_EXENTO = AVALUO_TOTAL
    --   Para predios con TIPO = 'PA'
    --     SIM_PREDIO.AVALUO_EXENTO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios compuestos
    --     SIM_PREDIO.AVALUO_EXENTO = sum(SIM_PREDIO[parte].AVALUO_EXENTO)
    --   Para predios no compuestos
    --     SIM_PREDIO.AVALUO_EXENTO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios habitacionales (COD_DESTINO = 'H', compuestos o no)
    --     SIM_PREDIO.AVALUO_EXENTO = max(AVALUO_EXENTO, SIMULACION.AVALUO_EXENTO_HAB_PROYECTADO)
    --   SIM_PREDIO.AVALUO_AFECTO = AVALUO_TOTAL - AVALUO_EXENTO

    -- exencion para predios en comunas en TASA_COMUNA
    update reavaluo.sim_predio p
      join reavaluo.simulacion s
            on s.id = p.id_simulacion
      join reavaluo.tasa_comuna c
            on c.id_simulacion = coalesce(s.id_simulacion_avaluo, s.id)
           and c.cod_comuna = p.cod_comuna
       set p.avaluo_exento_comuna = (1 - c.tasa) * coalesce(p.avaluo_total, 0)
     where p.id_simulacion = p_id_simulacion;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento.update 1/5 finalizado');
    commit;
    
    -- exencion por excepciones es columna virtual: avaluo_exento_factor
    -- (omitiendo bienes comunes, que no tienen exencion)
    
    -- exencion para predios compuestos
    update reavaluo.sim_predio p
      join (select pc.rol_predio,
                   sum(pa.avaluo_exento) avaluo_exento
              from reavaluo.sim_predio pa
              join reavaluo.simulacion s
                    on s.id = pa.id_simulacion
              join reavaluo.sim_predio_compuesto pc
                    on pc.id_simulacion = coalesce(s.id_simulacion_avaluo, s.id)
                   and pc.rol_parte = pa.rol
             where pa.id_simulacion = p_id_simulacion
               and pa.tipo = 'PA'
             group by pc.rol_predio) partes
            on p.id_simulacion = p_id_simulacion and
               p.rol = partes.rol_predio
       set p.avaluo_exento_partes = coalesce(partes.avaluo_exento, 0)
     where p.id_simulacion = p_id_simulacion
       and p.tipo = 'RP';

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento.update 2/5 finalizado');
    commit;
    
    -- para predios habitacionales (omitiendo bienes comunes y partes), 
    -- se asigna avaluo exento habitacional
    update reavaluo.sim_predio p
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
       set p.avaluo_exento_habitacional = least(s.avaluo_exento_hab, p.avaluo_total)
                                        -- least para no excederse del monto del predio
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA')
       and p.cod_destino = 'H';

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento.update 3/5 finalizado');
    commit;

    -- para predios que fueron habitacionales (omitiendo bienes comunes y partes), 
    -- con avaluo <= exencion habitacional, y que este habitado por su propietario (como averiguo esto?)
    -- se asigna avaluo exento habitacional
    update reavaluo.sim_predio p
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
       set p.avaluo_exento_habitacional = least(s.avaluo_exento_hab, p.avaluo_total)
                                        -- least para no excederse del monto del predio
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA')
       and p.cod_destino <> 'H'
       and p.otro like '%H%'
       and p.avaluo_total <= s.avaluo_exento_hab;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento.update 4/5 finalizado');
    commit;

    update reavaluo.sim_predio p
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
       set p.avaluo_exento_total = p.avaluo_total
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA')
       and p.avaluo_total <= s.avaluo_no_agricola_exencion_total;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento.update 5/5 finalizado');
    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento() finalizado');
    commit;
end;
//

delimiter ;
