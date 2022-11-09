use avaluo20;

delimiter ;
drop procedure if exists duplica_proceso;

delimiter //
create 
-- definer = jnavarro 
procedure duplica_proceso(
    p_id_proceso_base int
)
modifies sql data
begin
    declare l_simulacion int;

    select coalesce(max(s.simulacion), 0) + 1
      into l_simulacion
      from proceso s
      join eac_operacion e
            on e.eac = s.eac;

    insert into proceso(
           eac,
           origen,
           simulacion,
           id_catastro,
           tipo,
           tipo_simulacion,
           es_final,
           descripcion,
           fecha_creacion,
           fecha_proceso,
           cuota_base_minima,
           ipc_desde_creacion,
           factor_linea_terreno,
           factor_linea_construccion,
           factor_r,
           piso_ref,
           uf,
           semestre_uf,
           moneda,
           avaluo_no_agricola_exencion_total,
           procesa_solo_setup,
           procesa_solo_sne,
           usa_parametros_terreno,
           calcula_factor_frente_fondo,
           calcula_avaluo_exento_habitacional,
           calcula_cuota_comparacion,
           ano_depreciacion
    )
    select 
           eac,
           origen,
           l_simulacion,
           get_id_catastro(),
           tipo,
           tipo_simulacion,
           0,         -- es_final
           descripcion,
           now(),
           sysdate(), -- revisar esto!
           cuota_base_minima,
           ipc_desde_creacion,
           factor_linea_terreno,
           factor_linea_construccion,
           factor_r,
           piso_ref,
           uf,
           semestre_uf,
           moneda,
           avaluo_no_agricola_exencion_total,
           procesa_solo_setup,
           procesa_solo_sne,
           usa_parametros_terreno,
           calcula_factor_frente_fondo,
           calcula_avaluo_exento_habitacional,
           calcula_cuota_comparacion,
           ano_depreciacion
      from proceso
     where id = p_id_proceso_base;
end;
//

delimiter ;
