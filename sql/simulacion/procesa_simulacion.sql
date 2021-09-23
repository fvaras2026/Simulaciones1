delimiter ;
drop procedure if exists procesa_simulacion;

delimiter //
create 
-- definer = jnavarro
procedure procesa_simulacion(
    p_eac varchar(10),
    p_tipo varchar(5), -- 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)'
    p_descripcion varchar(100),
    inout p_simulacion int
) modifies sql data
begin
    call crea_simulacion(p_eac, p_tipo, p_descripcion, p_simulacion);
    
    call modifica_clase_calidad(            p_eac, p_simulacion);
    call calcula_avaluo_lineas_construccion(p_eac, p_simulacion);
    call calcula_avaluo_lineas_terreno(     p_eac, p_simulacion);
    call calcula_avaluo_predios(            p_eac, p_simulacion);
    call calcula_avaluo_proyectado(         p_eac, p_simulacion);
    call calcula_factor_exencion(           p_eac, p_simulacion);
    call calcula_avaluo_exento_anterior(    p_eac, p_simulacion);
    call calcula_avaluo_exento(             p_eac, p_simulacion);
    call calcula_contribuciones(            p_eac, p_simulacion);
end;
//

delimiter ;

/*
prueba:
    call procesa_simulacion(
        '14',
        'P',
        'prueba',
        @simulacion);
*/
