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
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios compuestos (TODO: ver nota de mas abajo)
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = sum(SIM_PREDIO[parte].AVALUO_EXENTO)
    --   Para predios no compuestos
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios habitacionales (COD_DESTINO = 'H', compuestos o no)
    --     SIM_PREDIO.AVALUO_EXENTO_ANTERIOR_AJUSTADO = max(AVALUO_EXENTO_ANTERIOR_AJUSTADO, SIMULACION.AVALUO_EXENTO_HAB_ANTERIOR)

    -- exencion total para predios en comunas en TASA_COMUNA, con tasa 0
    update sim_predio p
      join tasa_comuna c on c.cod_comuna = p.cod_comuna and c.tasa = 0
       set p.avaluo_exento_anterior_ajustado = coalesce(p.avaluo_total_anterior, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- exencion por excepciones, para copropiedades (CO), partes (PA) y predios no compuestos (RI)
    update sim_predio p
       set p.avaluo_exento_anterior_ajustado = coalesce(p.factor_exencion * p.avaluo_total_anterior, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo in ('CO', 'PA', 'RI');
    
    -- exencion para predios compuestos
    update sim_predio p
      join (select pc.rol_predio,
                   sum(pa.avaluo_exento_anterior_ajustado) avaluo_exento
              from sim_predio_compuesto pc
              join sim_predio pa
                    on pa.eac = p_eac
                   and pa.simulacion = p_simulacion
                   and pa.rol = pc.rol_parte
             where pc.eac = p_eac
               and pc.simulacion = p_simulacion
             group by pc.rol_predio) partes
            on partes.rol_predio = p.rol 
       set p.avaluo_exento_anterior_ajustado = coalesce(partes.avaluo_exento, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo = 'RP';
    
    -- TODO: falta comparar una eventual exencion en el predio compuesto con la exencion de sus partes,
    --       si la exencion del predio compuesto fuese mayor nos quedamos con ella

    -- para predios habitacionales, se asigna avaluo exento habitacional proyectado,
    -- si el calculado fuese menor
    update sim_predio p
      join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
       set p.avaluo_exento_anterior_ajustado = least(s.avaluo_exento_hab_anterior, p.avaluo_total_anterior) -- least para no excederse del monto del predio
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo in ('RI', 'RP')
       and p.cod_destino = 'H'
       and p.avaluo_exento_anterior_ajustado < s.avaluo_exento_hab_anterior;
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_exento_anterior('14', 0);
*/
