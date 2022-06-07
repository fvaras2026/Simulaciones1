use avaluo20;

delimiter ;
drop procedure if exists calcula_valor_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_valor_terreno(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_valor_terreno') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_valor_terreno');

    update predio pre
      join linea lin
            on lin.id_simulacion = p_id_simulacion
           and lin.tipo_terreno = 1
           and lin.rol = pre.rol
      join simulacion sim
            on sim.id = p_id_simulacion
      left join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = p_cod_comuna 
           and aho.cod_ah = lin.cod_ah
       set lin.factor_comuna_ah_calc = coalesce(aho.factor, 1),
           lin.valor_unitario = round(round(aho.valor_uf * coalesce(aho.factor, 1) * sim.factor_linea_terreno * sim.uf) * sim.ipc_desde_creacion)
     where pre.id_simulacion = p_id_simulacion
       and pre.cod_comuna = p_cod_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, concat('calcula_valor_terreno(), comuna ', p_cod_comuna, ' finalizado'));
    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_valor_terreno');
end;
//

delimiter ;
