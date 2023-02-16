delimiter ;
drop procedure if exists crea_salidas;

delimiter //
create 
-- definer = jnavarro
procedure crea_salidas(
    p_eac varchar(10),
    p_id_simulacion int
) modifies sql data
begin
    insert into sim_predio(
           id_simulacion,
           rol,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_comuna,
           manzana,
           num_predio,
           rol_actual,
           cod_comuna_actual,
           manzana_actual,
           num_predio_actual,
           cod_destino,
           cod_ubicacion,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           cod_exencion2,
           ano_exencion2,
           otro,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           avaluo_total_anterior,
           avaluo_exento_anterior,
           avaluo_exento_anterior_externo,
           avaluo_global,
           hay_reavaluo,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_sobretasa,
           hay_sobretasa)
    select p_id_simulacion,
           pea.rol,
           pea.eac_base,
           pea.tipo,
           pea.tiene_bien_comun,
           pre.cod_comuna,
           pre.manzana,
           pre.num_predio,
           pea.rol rol_actual,
           pre.cod_comuna cod_comuna_actual,
           pre.manzana manzana_actual,
           pre.num_predio num_predio_actual,
           pea.cod_destino,
           pea.cod_ubicacion,
           coalesce(pea.superficie, 0),
           pea.ano_vigencia_desde,
           pea.ano_vigencia_hasta,
           coalesce(pea.piso_maximo, 1),
           pea.cod_exencion1,
           pea.ano_exencion1,
           pea.cod_exencion2,
           pea.ano_exencion2,
           pea.otro,
           case when pea.cod_destino = 'H' then coalesce(t.tasa, sant.tasa_menor)
                                           else coalesce(t.tasa, sant.tasa_mayor)
           end,
           coalesce(t.tasa, sant.tasa_mayor),
           case when pea.cod_destino = 'H' then coalesce(t.tasa, s.tasa_menor)
                                           else coalesce(t.tasa, s.tasa_mayor)
           end,
           coalesce(t.tasa, s.tasa_mayor),
           coalesce(pea.avaluo_total_anterior, 0),
           coalesce(pea.avaluo_exento_anterior, 0),
           cnt.cnt_pre_avl_exe_ajus,
           pea.avaluo_global,
           0, -- hay_reavaluo,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_sobretasa,
           0  -- hay_sobretasa
      from predio_eac pea
      join predio pre
            on pre.rol = pea.rol
      left join stg_contribucion cnt
            on cnt.rol = pea.rol
      join simulacion sant
            on sant.eac = pea.eac_base
           and sant.es_final = 1 
      join simulacion s
            on s.id = p_id_simulacion
      left join tasa_comuna t 
            on t.id_simulacion = p_id_simulacion
           and t.cod_comuna = pre.cod_comuna 
     where pea.eac = p_eac;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_predio iniciada');
    commit;

    insert into sim_linea(
           id_simulacion,
           eac,
           rol,
           num_linea,
           tipo,
           ano_construccion,
           cod_comuna,
           cod_destino,
           cod_clase_catastro,
           calidad_catastro,
           superficie,
           numero_piso,
           frente,
           fondo_externo,
           cod_excepcion_catastro,
           factor_excepcion_catastro,
           factor_otros,
           cod_condicion,
           factor_condicion)
    select p_id_simulacion,
           lin.eac,
           lin.rol,
           lin.num_linea,
           lin.tipo,
           lin.ano_construccion,
           pre.cod_comuna,
           lin.cod_destino,
           lin.cod_clase,
           lin.calidad,
           coalesce(lin.superficie, 0),
           lin.numero_piso,
           lin.frente,
           lin.fondo,
           lin.cod_excepcion,
           lin.factor_excepcion,
           lin.factor_otros,
           lin.cod_condicion,
           lin.factor_condicion
      from linea lin
      join predio pre
            on pre.rol = lin.rol
     where lin.eac = p_eac;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_linea iniciada');
    commit;

    insert into sim_participacion_bien_comun(
           id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo)
    select p_id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
      from participacion_bien_comun
     where eac = p_eac;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_participacion_bien_comun iniciada');
    commit;

    insert into sim_predio_compuesto(
           id_simulacion,
           rol_predio,
           rol_parte)
    select p_id_simulacion,
           rol_predio,
           rol_parte
      from predio_compuesto
     where eac = p_eac;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla sim_predio_compuesto iniciada');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'crea_salidas() finalizado');
    commit;
end;
//

delimiter ;
