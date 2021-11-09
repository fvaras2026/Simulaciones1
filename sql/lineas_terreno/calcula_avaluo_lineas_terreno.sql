delimiter ;
drop procedure if exists calcula_avaluo_lineas_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_lineas_terreno(
    p_id_simulacion int
) modifies sql data
begin
    -- Calcula avaluo de linea de terreno, AVALUO_LINEA.AVALUO:
    --   SIM_LINEA.VALOR_UNITARIO = COMUNA_AREA_HOMOGENEA.VALOR_UF * AREA_HOMOGENEA.FACTOR * SIMULACION.FACTOR_LINEA_TERRENO * SIMULACION.UF
    --   SIM_LINEA.AVALUO         = VALOR_UNITARIO * SUPERFICIE * FACTOR_GUIA_TERRENO * FACTOR_TERRENO
    
    call registra_datos_linea_terreno(p_id_simulacion);
    call calcula_factor_altura(       p_id_simulacion);
    call calcula_factor_frente_fondo( p_id_simulacion);
    call calcula_factor_superficie(   p_id_simulacion);

    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      join simulacion sim
            on sim.id = p_id_simulacion
      left join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
       set -- lin.valor_unitario_uf = aho.valor_uf,
           lin.factor_comuna_ah  = coalesce(aho.factor, 1),
           lin.valor_unitario    = aho.valor_uf * coalesce(aho.factor, 1) * sim.factor_linea_terreno * sim.uf
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo in ('TA', 'TN');
       and lin.tipo_terreno = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'update sim_linea.valor_unitario finalizado');
    commit;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_lineas_terreno() finalizado');
    commit;
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_lineas_terreno('14', 0);
    select *
      from sim_linea
	 where eac = '14'
       and simulacion = 0;
*/
