delimiter ;
drop procedure if exists calcula_avaluo_exento_anterior;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_exento_anterior(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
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

    -- exencion total para predios en comunas en TASA_COMUNA, con tasa 0
    update sim_predio p
      join tasa_comuna c on c.cod_comuna = p.cod_comuna and c.tasa = 0
       set p.avaluo_exento_comuna_anterior = coalesce(p.avaluo_total_anterior, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- exencion por excepciones, omitiendo bienes comunes (no tienen exencion)
    update sim_predio p
       set p.avaluo_exento_factor_anterior = coalesce(p.factor_exencion * p.avaluo_total_anterior, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo != 'BC';
    
    -- exencion para predios compuestos
    update sim_predio p
      join (select pc.rol_predio,
                   sum(pa.avaluo_exento_anterior_ajustado) avaluo_exento_anterior
              from sim_predio_compuesto pc
              join sim_predio pa
                    on pa.eac = p_eac
                   and pa.simulacion = p_simulacion
                   and pa.rol = pc.rol_parte
             where pc.eac = p_eac
               and pc.simulacion = p_simulacion
             group by pc.rol_predio) partes
            on partes.rol_predio = p.rol 
       set p.avaluo_exento_partes_anterior = coalesce(partes.avaluo_exento_anterior, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo = 'RP';
    
    -- para predios habitacionales, se asigna avaluo exento habitacional proyectado
    update sim_predio p
      join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
       set p.avaluo_exento_habita_anterior = least(s.avaluo_exento_hab_anterior, p.avaluo_total_anterior) 
                                          -- least para no excederse del monto del predio
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo in ('RI', 'RP')
       and p.cod_destino = 'H';
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_exento_anterior('14', 0);
*/
