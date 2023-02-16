delimiter ;
drop procedure if exists crea_salida_simulacion;

delimiter //
create 
-- definer = jnavarro 
procedure crea_salida_simulacion(
    p_id_simulacion int
) modifies sql data
begin
    truncate table sal_simulacion;
    truncate table sal_factor_avaluo_global;
    
    insert into sal_simulacion(
           id_simulacion,
           id_simulacion_avaluo,
           simulacion,
           simulacion_avaluo,
           activo,
           tasa_menor,
           tasa_mayor,
           factor_ajuste_terreno,
           factor_ajuste_construccion,
           exencion_habitacional,
           monto_cambio_tasa)
    select s.id id_simulacion,
           sa.id id_simulacion_avaluo,
           concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
           concat(sa.origen, lpad(sa.simulacion, 3, '0')) as simulacion_avaluo,
           1 as activo,
           s.tasa_menor,
           s.tasa_mayor,
           coalesce(s.factor_linea_terreno, sa.factor_linea_terreno) factor_ajuste_terreno,
           coalesce(s.factor_linea_construccion, sa.factor_linea_construccion) factor_ajuste_construccion,
           s.avaluo_exento_hab exencion_habitacional,
           s.avaluo_cambio_tasa monto_cambio_tasa
      from simulacion s
      join simulacion sa
            on sa.id = coalesce(s.id_simulacion_avaluo, s.id)
     where s.id = p_id_simulacion;

    insert into sal_factor_avaluo_global(
           id_simulacion,
           simulacion,
           eac_origen,
           factor)
    select fag.id_simulacion,
           concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
           fag.eac_origen, 
           fag.factor
      from simulacion s
      join factor_avaluo_global fag
            on fag.id_simulacion = s.id
     where s.id = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'crea_salida_simulacion() finalizado');
    commit;
end;
//

delimiter ;
