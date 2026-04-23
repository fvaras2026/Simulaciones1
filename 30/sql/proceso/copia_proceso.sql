delimiter ;

drop procedure if exists avaluo30.copia_proceso;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.copia_proceso(
    p_id_proceso_base int,
    p_id_param_proceso int,
    out p_id_proceso_creado int
) modifies sql data
begin
    declare l_simulacion int;

    select max(s.simulacion)
      into l_simulacion
      from av30_proceso.param_proceso pp 
      join av30_proceso.proceso s
            on s.tipo = 'simulacion'
           and s.eac = pp.eac
     where pp.id = p_id_param_proceso
       -- and s.simulacion < 100; -- las simulaciones >= 100 son un espacio para otras simulaciones
       ;

    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_param_proceso,
           rol,
           cod_comuna,
           id_conjunto_predios,
           tasa1,
           tasa2,
           -- param proceso
           id_param_factor_avaluo_global,
           -- param suelo
           id_param_factor_distancia_camino,
           id_param_valor_suelo,
           -- param terreno
           -- id_param_area_homogenea,
           id_param_datos_terreno_predio,
           id_param_datos_terreno_linea,
           id_param_factor_altura,
           id_param_factor_frente_fondo,
           id_param_factor_superficie,
           id_param_frente,
           id_param_valor_terreno,
           -- param construccion
           usa_ml_construccion,
           id_param_coef_construccion_ml,
           id_param_factor_comercial,
           id_param_factor_construccion,
           id_param_factor_construccion_altura,
           id_param_factor_depreciacion,
           id_param_sin_coef_altura,
           id_param_valor_construccion,
           -- param predio
           id_param_damnificado,
           id_param_dfl2,
           id_param_exencion,
           id_param_sne,
           id_param_tipo_sne_carta,
           id_param_ubicacion,
           -- param giro
           id_param_comuna_exenta,
           id_param_tasa,
           id_param_bam,
           id_param_sin_sobretasa,
           -- otros
           id_catastro,
           id_avaluo,
           tipo,
           es_final,
           descripcion,
           fecha_proceso
           -- por ahora...
           -- moneda_construccion,
           -- moneda_terreno
    )
    select p.eac,
           coalesce(l_simulacion, 0) + 1,
           p_id_param_proceso,
           null, -- rol
           null, -- cod_comuna
           null, -- id_conjunto_predios
           p.tasa1,
           p.tasa2,
           -- param proceso
           p.id_param_factor_avaluo_global,
           -- param suelo
           p.id_param_factor_distancia_camino,
           p.id_param_valor_suelo,
           -- param terreno
           -- p.id_param_area_homogenea,
           p.id_param_datos_terreno_predio,
           p.id_param_datos_terreno_linea,
           p.id_param_factor_altura,
           p.id_param_factor_frente_fondo,
           p.id_param_factor_superficie,
           p.id_param_frente,
           p.id_param_valor_terreno,
           -- param construccion
           p.usa_ml_construccion,
           p.id_param_coef_construccion_ml,
           p.id_param_factor_comercial,
           p.id_param_factor_construccion,
           p.id_param_factor_construccion_altura,
           p.id_param_factor_depreciacion,
           p.id_param_sin_coef_altura,
           p.id_param_valor_construccion,
           -- param predio
           p.id_param_damnificado,
           p.id_param_dfl2,
           p.id_param_exencion,
           p.id_param_sne,
           p.id_param_tipo_sne_carta,
           p.id_param_ubicacion,
           -- param giro
           p.id_param_comuna_exenta,
           p.id_param_tasa,
           p.id_param_bam,
           p.id_param_sin_sobretasa,
           -- otros
           p.id_catastro,
           -1, -- id_avaluo, se restablece luego con el id generado
           p.tipo,
           0, -- es_final
           p.descripcion,
           sysdate()
      from av30_proceso.proceso p 
     where p.id = p_id_proceso_base;

    set p_id_proceso_creado := last_insert_id();

    -- id_avaluo <- id_proceso (al calcular solo giro, esto puede modificarse, posteriormente)
    update av30_proceso.proceso
       set id_avaluo = id
     where id = p_id_proceso_creado
       and id_avaluo = -1;

    -- set simulacion=0 si corresponde
    update av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
           and pp.es_simulacion0 = 1
      left join av30_proceso.proceso s0 
            on s0.tipo = 'simulacion'
           and s0.eac = s.eac
           and s0.simulacion = 0
       set s.simulacion = 0
     where s.id = p_id_proceso_creado
       and s0.id is null;
end;
//

delimiter ;
