delimiter ;
drop procedure if exists reavaluo.calcula_avaluo_exento_anterior;

delimiter //
create 
-- definer = jnavarro 
procedure reavaluo.calcula_avaluo_exento_anterior(
    p_id_simulacion int
) modifies sql data
begin
    -- Recalcula avaluo exento anterior (SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO), 
    -- mediante algoritmo de [avaluo exento]
    -- usando SIM_PREDIO.AVALUO_TOTAL_ANTERIOR, y SIMULACION.AVALUO_EXENTO_HAB_ANTERIOR

    -- (se calcula primero para partes) (se omiten bienes comunes)
    --   Para predios en comunas en TASA_COMUNA, con tasa = 0
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = AVALUO_TOTAL
    --   Para predios con TIPO = 'PA'
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL_ANTERIOR (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios compuestos (TODO: ver nota de mas abajo)
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = sum(SIM_PREDIO[parte].AVALUO_EXENTO)
    --   Para predios no compuestos
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL_ANTERIOR (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios habitacionales (COD_DESTINO = 'H', compuestos o no)
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = max(AVALUO_EXENTO_ANTERIOR_AJUSTADO, SIMULACION.AVALUO_EXENTO_HAB_ANTERIOR)

    -- exencion para predios en comunas en TASA_COMUNA
    update reavaluo.sim_predio p
      join reavaluo.tasa_comuna c 
            on c.id_simulacion = p_id_simulacion
           and c.cod_comuna = p.cod_comuna
       set p.avaluo_exento_comuna_anterior = (1 - c.tasa) * coalesce(p.avaluo_total_anterior, 0)
     where p.id_simulacion = p_id_simulacion;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento_anterior.update 1/3 finalizado');
    commit;

    -- exencion por excepciones es columna virtual: avaluo_exento_factor_anterior
    -- (omitiendo bienes comunes, que no tienen exencion)
    
    -- exencion para predios compuestos
    update reavaluo.sim_predio p
      join (select pc.rol_predio,
                   sum(pa.avaluo_exento_anterior_ajustado) avaluo_exento_anterior
              from reavaluo.sim_predio_compuesto pc
              join reavaluo.sim_predio pa
                    on pa.id_simulacion = p_id_simulacion
                   and pa.rol = pc.rol_parte
             where pc.id_simulacion = p_id_simulacion
             group by pc.rol_predio) partes
            on p.id_simulacion = p_id_simulacion and
               p.rol = partes.rol_predio
       set p.avaluo_exento_partes_anterior = coalesce(partes.avaluo_exento_anterior, 0)
     where p.id_simulacion = p_id_simulacion
       and p.tipo = 'RP';

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento_anterior.update 2/3 finalizado');
    commit;
    
    -- para predios habitacionales (omitiendo bienes comunes y partes), 
    -- se asigna avaluo exento habitacional proyectado
    update reavaluo.sim_predio p
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
       set p.avaluo_exento_habita_anterior = least(s.avaluo_exento_hab_anterior, p.avaluo_total_anterior) 
                                          -- least para no excederse del monto del predio
     where p.id_simulacion = p_id_simulacion
       and p.tipo not in ('BC', 'PA')
       and p.cod_destino = 'H';

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento_anterior.update 3/3 finalizado');
    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_exento_anterior() finalizado');
    commit;
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_exento_anterior('14', 0);
*/
