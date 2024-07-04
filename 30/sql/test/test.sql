delimiter ;

drop procedure if exists avaluo30.crea_base_test;
drop procedure if exists avaluo30.procesa_test;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.crea_base_test(
    p_nombre_parametros varchar(100),
    p_tasa decimal(5,3),
    p_nombre_test varchar(100)
) modifies sql data
begin
    declare l_id_proceso int;

    call avaluo30.simula_sobre_tipo_catastro(
        p_nombre_parametros,
        p_tasa,
        'test',         -- tipo catastro
        'test - base',  -- tipo proceso (simulacion)
        p_nombre_test,
        l_id_proceso
    );

    update av30_proceso.proceso p
      join av30_proceso.test t
            on t.nombre = p_nombre_test
       set p.id_test = t.id
     where p.id = l_id_proceso;
    
    commit;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.procesa_test(
    p_nombre_test varchar(100),
    out p_id_proceso int
) modifies sql data
begin
    declare l_simulacion int;

    set autocommit = 0;

    select max(t.simulacion)
      into l_simulacion
      from av30_proceso.proceso b
      left join av30_proceso.proceso t
            on t.tipo = 'test'
           and t.id_test_base = b.id
     where b.tipo = 'test - base'
       and b.descripcion = p_nombre_test;

    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_param_proceso,
           tasa,
           -- param proceso
           id_param_factor_avaluo_global,
           -- param suelo
           id_param_factor_distancia_camino,
           id_param_valor_suelo,
           -- param terreno
           id_param_datos_terreno_predio,
           id_param_datos_terreno_linea,
           id_param_factor_altura,
           id_param_factor_superficie,
           id_param_frente,
           id_param_valor_terreno,
           -- param construccion
           id_param_factor_comercial,
           id_param_factor_construccion,
           id_param_factor_depreciacion,
           id_param_valor_construccion,
           -- param predio
           id_param_damnificado,
           id_param_dfl2,
           id_param_sne,
           id_param_tipo_sne_carta,
           id_param_ubicacion,
           -- param giro
           id_param_tasa,
           id_param_bam,
           id_param_sin_sobretasa,
           -- otros
           id_catastro,
           id_test_base,
           id_avaluo,
           tipo,
           es_final,
           descripcion,
           fecha_proceso
    )
    select b.eac,
           coalesce(l_simulacion, 0) + 1,
           b.id_param_proceso,
           b.tasa,
           -- param proceso
           b.id_param_factor_avaluo_global,
           -- param suelo
           b.id_param_factor_distancia_camino,
           b.id_param_valor_suelo,
           -- param terreno
           b.id_param_datos_terreno_predio,
           b.id_param_datos_terreno_linea,
           b.id_param_factor_altura,
           b.id_param_factor_superficie,
           b.id_param_frente,
           b.id_param_valor_terreno,
           -- param construccion
           b.id_param_factor_comercial,
           b.id_param_factor_construccion,
           b.id_param_factor_depreciacion,
           b.id_param_valor_construccion,
           -- param predio
           b.id_param_damnificado,
           b.id_param_dfl2,
           b.id_param_sne,
           b.id_param_tipo_sne_carta,
           b.id_param_ubicacion,
           -- param giro
           b.id_param_tasa,
           b.id_param_bam,
           b.id_param_sin_sobretasa,
           -- otros
           b.id_catastro,
           b.id,   -- id_test_base
           -1,     -- id_avaluo, se restablece luego con el id generado
           'test', -- tipo
           0,      -- es_final
           b.descripcion,
           sysdate()
      from av30_proceso.proceso b
     where b.tipo = 'test - base'
       and b.descripcion = p_nombre_test;

    -- id_avaluo <- id_proceso (al calcular solo giro, esto puede modificarse, posteriormente)
    set p_id_proceso := last_insert_id();
    update av30_proceso.proceso
       set id_avaluo = id
     where id = p_id_proceso
       and id_avaluo = -1;

    call avaluo30.procesa_simulacion(p_id_proceso);

    update av30_proceso.proceso p
      join av30_proceso.test t
            on t.nombre = p_nombre_test
       set p.id_test = t.id
     where p.id = p_id_proceso;

    commit;
end;
//

delimiter ;
