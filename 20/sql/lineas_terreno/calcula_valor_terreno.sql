use avaluo20;

delimiter ;
drop procedure if exists calcula_valor_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_valor_terreno(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_valor_terreno') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_valor_terreno');

    update linea lin
      join proceso sim
            on sim.id = p_id_proceso
      join eac
            on eac.eac = sim.eac        
      left join area_homogenea aho
            on aho.id_proceso = p_id_proceso
           and aho.cod_comuna = p_cod_comuna 
           and aho.cod_ah = lin.cod_ah
      -- actualizacion valor UF a moneda EAC
      left join cambio_moneda cam
            on cam.moneda1 = sim.semestre_uf
           and cam.moneda2 = eac.moneda
      left join cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = eac.moneda
           and camd.moneda2 = sim.semestre_uf
       set lin.factor_comuna_ah_calc = coalesce(aho.factor, 1),
           lin.valor_unitario =
               case when camd.factor_actualizacion is not null then
                   -- ajuste hacia atras
                   round(round(aho.valor_uf 
                               * coalesce(aho.factor, 1)
                               * sim.factor_linea_terreno 
                               * sim.uf) 
                         / camd.factor_actualizacion) 
               else
                   -- ajuste hacia adelante
                   round(round(aho.valor_uf 
	                           * coalesce(aho.factor, 1)
	                           * sim.factor_linea_terreno 
                               * sim.uf) 
                         * coalesce(cam.factor_actualizacion, 1)) 
	           end
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_terreno = 1;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_valor_terreno');
end;
//

delimiter ;
