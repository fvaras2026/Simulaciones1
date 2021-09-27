delimiter ;
drop procedure if exists calcula_avaluo_exento;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_exento(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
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

    -- exencion total para predios en comunas en TASA_COMUNA, con tasa 0
    update sim_predio p
      join tasa_comuna c on c.cod_comuna = p.cod_comuna and c.tasa = 0
       set p.avaluo_exento = coalesce(p.avaluo_total, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- exencion por excepciones, para copropiedades (CO), partes (PA) y predios no compuestos (RI)
    update sim_predio p
       set p.avaluo_exento = coalesce(p.factor_exencion * p.avaluo_total, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo in ('CO', 'PA', 'RI');

-- lo anterior deberia ser para tipo not in (BC, RP)
    
    -- exencion para predios compuestos
    update sim_predio p
      join (select pc.rol_predio,
                   sum(pa.avaluo_exento) avaluo_exento
              from sim_predio_compuesto pc
              join sim_predio pa
                    on pa.eac = p_eac
                   and pa.simulacion = p_simulacion
                   and pa.rol = pc.rol_parte
             where pc.eac = p_eac
               and pc.simulacion = p_simulacion
             group by pc.rol_predio) partes
            on partes.rol_predio = p.rol 
       set p.avaluo_exento = coalesce(partes.avaluo_exento, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo = 'RP';
    
    -- TODO: revisar exencion de predios compuestos!
 
    -- para predios habitacionales, se asigna avaluo exento habitacional proyectado,
    -- si el calculado fuese menor
    update sim_predio p
      join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
       set p.avaluo_exento = least(s.avaluo_exento_hab_proyectado, p.avaluo_total)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo in ('RI', 'RP')
       and p.cod_destino = 'H'
       and p.avaluo_exento < s.avaluo_exento_hab_proyectado;
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_exento('14', 0);
*/
