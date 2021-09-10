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
    
    -- exencion por codigos de exencion
    update sim_predio p
      join eac 
            on eac.eac = p_eac
      left join exencion e1 
            on e1.cod_exencion = p.cod_exencion1
           and (p.ano_exencion1 is null or p.ano_exencion1 >= eac.ano) 
      left join exencion e2 
            on e2.cod_exencion = p.cod_exencion2
           and (p.ano_exencion2 is null or p.ano_exencion2 >= eac.ano) 
       set p.factor_exencion1 = coalesce(e1.factor, 0),
           p.factor_exencion2 = coalesce(e2.factor, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- exencion configurada
    update sim_predio p
      join exencion_predio e 
            on e.eac = p_eac
           and e.simulacion = p_simulacion
           and e.rol = p.rol 
       set p.cod_exencion = e.cod_exencion,
           p.factor_exencion = e.factor_exencion
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- exencion por excepciones, para partes (PA) y predios no compuestos (RI)
    update sim_predio p
       set p.avaluo_exento = coalesce(p.factor_exencion_max * p.avaluo_total, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion
       and p.tipo in ('PA', 'RI');
    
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
    
    -- para predios habitacionales, se asigna avaluo exento habitacional proyectado,
    -- si el calculado fuese menor
    update sim_predio p
      join simulacion s
            on s.eac = p_eac
           and s.simulacion = p_simulacion
       set p.avaluo_exento = s.avaluo_exento_hab_proyectado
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
12:59:37	call calcula_avaluo_exento('14', 0)	Error Code: 1048. Column 'avaluo_exento' cannot be null	0.0014 sec

*/
