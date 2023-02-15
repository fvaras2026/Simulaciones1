use avaluo20;

delimiter ;
drop procedure if exists calcula_avaluo_exento;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_exento(
    p_id_proceso int,
    -- p_calcula_avaluo_exento_habitacional int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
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

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento');

    -- exencion para predios en comunas exentas

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_comuna');

    -- TODO: ver si esto puede generalizarse: avaluo_exento_comuna = avaluo_total * (100 - tasa) / 100
    
    update predio p
      join proceso_tasa t
            on t.id_proceso = p.id_proceso
           and t.cod_comuna = p.cod_comuna
           and t.cod_destino is null
           and t.tasa = 0 
           and t.desde_avaluo = 0
           and t.hasta_avaluo is null
           and t.es_final = 1
       set p.avaluo_exento_comuna = p.avaluo_total
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_comuna');

    -- exencion por excepciones es columna virtual: avaluo_exento_factor
    -- (omitiendo bienes comunes, que no tienen exencion)
    
    -- exencion para predios compuestos

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_partes');

    update predio p
      join (select pp.rol,
                   sum(pa.avaluo_exento) avaluo_exento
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
       set p.avaluo_exento_partes = coalesce(partes.avaluo_exento, 0)
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo = 'RP';

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_partes');

    /*
    -- lo que sigue se realiza ahora automaticamente, la columna avaluo_exento_habitacional es calculada
    -- para predios habitacionales (omitiendo bienes comunes y partes), 
    -- se asigna avaluo exento habitacional
    if p_calcula_avaluo_exento_habitacional = 1 then
        call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_habitacional');
    
        update predio p
          join proceso_tasa t
                on t.id_proceso = p.id_proceso
               and t.es_final = 1
               and t.cod_comuna is null
               and t.cod_destino = 'H'
               and t.tasa = 0 
           set p.avaluo_exento_habitacional = least(t.hasta_avaluo, p.avaluo_total)
                                        -- least para no excederse del monto del predio
         where p.id_proceso = p_id_proceso
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
           and p.cod_destino = 'H';

        call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_habitacional');
    
        -- para predios que fueron habitacionales (omitiendo bienes comunes y partes), 
        -- con avaluo <= exencion habitacional, y que este habitado por su propietario (como averiguo esto?)
        -- se asigna avaluo exento habitacional

        call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_habitacional (predios que fueron habitacionales)');
    
        update predio p
          join proceso_tasa t
                on t.id_proceso = p.id_proceso
               and t.es_final = 1
               and t.cod_comuna is null
               and t.cod_destino = 'H'
               and t.tasa = 0 
           set p.avaluo_exento_habitacional = least(t.hasta_avaluo, p.avaluo_total)
                                        -- least para no excederse del monto del predio
         where p.id_proceso = p_id_proceso
           and p.cod_comuna = p_cod_comuna
           and p.tipo not in ('BC', 'PA')
           and p.cod_destino <> 'H'
           and p.otro like '%H%'
           and p.avaluo_total <= t.hasta_avaluo;

        call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_habitacional (predios que fueron habitacionales)');
    end if;
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_total');
    */
    
    -- TODO:
    --    1. avaluo_no_agricola_exencion_total debe llevarse a tabla predio,
    --       y de esa forma avaluo_exento_total puede pasar a ser calculado
    --    2. si el proceso es agricola o no agricola (es decir, si un proceso no puede incluir a la vez
    --       predios agricolas y no agricolas), entonces debe haber una columna en proceso que indique
    --       si es agricola o no agricola, y la columna avaluo_no_agricola_exencion_total debe renombrarse a
    --       avaluo_exencion_total, y sirve para procesos agricolas y no agricolas
    
    update predio p
      join proceso s
            on s.id = p_id_proceso
       set p.avaluo_exento_total = p.avaluo_total
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and p.tipo not in ('BC', 'PA')
       and p.avaluo_total <= s.avaluo_no_agricola_exencion_total;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento, update predio.avaluo_exento_total');
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento');   
end;
//

delimiter ;
