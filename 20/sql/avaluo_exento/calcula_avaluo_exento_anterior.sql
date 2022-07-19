use avaluo20;

-- TODO: las columnas "anterior" deberian procesarse sobre los predios del catastro
--       (y no de la simulacion), con simulacion.exencion_habitacional 
--       (la simulacion que corresponda, del catastro o de la simulacion)

delimiter ;
drop procedure if exists calcula_avaluo_exento_anterior;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_exento_anterior(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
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

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior, update predio.avaluo_exento_comuna_anterior');

    -- exencion para predios en comunas en TASA_COMUNA
    update predio p
      join tasa_comuna c 
            on c.id_proceso = p_id_proceso
           and c.cod_comuna = p.cod_comuna
       set p.avaluo_exento_comuna_anterior = (1 - c.tasa) * coalesce(p.avaluo_total_anterior, 0)
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior, update predio.avaluo_exento_comuna_anterior');

    -- exencion por excepciones es columna virtual: avaluo_exento_factor_anterior
    -- (omitiendo bienes comunes, que no tienen exencion)
    
    -- exencion para predios compuestos

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior, update predio.avaluo_exento_partes_anterior');

    update predio p
      join (select pp.rol,
                   sum(pa.avaluo_exento_anterior) avaluo_exento_anterior
              from predio pp
              join predio pa
                    on pa.id_proceso = p_id_proceso
                   and pa.rol_padre = pp.rol
                   and pa.tipo = 'PA'
             where pp.id_proceso = p_id_proceso
               and pp.cod_comuna = p_cod_comuna
             group by pp.rol) partes
            on p.id_proceso = p_id_proceso and
               p.rol = partes.rol
       set p.avaluo_exento_partes_anterior = coalesce(partes.avaluo_exento_anterior, 0)
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo = 'RP';

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior, update predio.avaluo_exento_partes_anterior');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior, update predio.avaluo_exento_habita_anterior');

    -- para predios habitacionales (omitiendo bienes comunes y partes), 
    -- se asigna avaluo exento habitacional proyectado
    /* version anterior, configuracion mas dura
    update predio p
      join proceso s
            on s.id = p_id_proceso
       set p.avaluo_exento_habita_anterior = least(s.avaluo_exento_hab_anterior, p.avaluo_total_anterior) 
                                          -- least para no excederse del monto del predio
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA')
       and p.cod_destino = 'H';
    */
    update predio p
      join eac_tasa t
            on t.eac = p.eac_base
           and t.cod_comuna is null
           and t.cod_destino = 'H'
           and t.tasa = 0 
       set p.avaluo_exento_habita_anterior = least(t.hasta_avaluo, p.avaluo_total_anterior)
                                          -- least para no excederse del monto del predio
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA')
       and p.cod_destino = 'H';
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior, update predio.avaluo_exento_habita_anterior');
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento_anterior');
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_exento_anterior('14', 0);
*/
