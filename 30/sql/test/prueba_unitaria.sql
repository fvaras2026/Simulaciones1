delimiter ;

drop procedure if exists avaluo30.crea_resultado_test;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.crea_resultado_test(
    p_nombre_parametros varchar(100),
    p_tasa decimal(5,3)
) modifies sql data
begin
    call avaluo30.simula_sobre_tipo_catastro(
        p_nombre_parametros,
        p_tasa,
        'test',
        'test - resultado esperado'
    );
end;
//

-- pendiente: procesa test

delimiter ;
