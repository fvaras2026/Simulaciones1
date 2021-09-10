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
    --   Para predios con TIPO = 'PARTE'
    --     SIM_PREDIO.AVALUO_EXENTO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios compuestos
    --     SIM_PREDIO.AVALUO_EXENTO = sum(SIM_PREDIO[parte].AVALUO_EXENTO)
    --   Para predios no compuestos
    --     SIM_PREDIO.AVALUO_EXENTO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios habitacionales (COD_DESTINO = 'H', compuestos o no)
    --     SIM_PREDIO.AVALUO_EXENTO = max(AVALUO_EXENTO, SIMULACION.AVALUO_EXENTO_HAB_PROYECTADO)
    --   SIM_PREDIO.AVALUO_AFECTO = AVALUO_TOTAL - AVALUO_EXENTO
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_exento('14', 0);
*/
