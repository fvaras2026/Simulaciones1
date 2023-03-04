use avaluo30;

delimiter ;
drop procedure if exists avaluo30.giro;
drop procedure if exists avaluo30.main_giro;
drop procedure if exists avaluo30.insert_proceso_giro;

delimiter //

create 
-- definer = jnavarro 
procedure giro() -- para pruebas
modifies sql data
begin
    call main_giro(55, 20231, 1.137);
    commit;
end;
//
    
create 
-- definer = jnavarro 
procedure main_giro(
    p_id_proceso int,
    p_moneda int,
    p_tasa decimal(5,3)
)
modifies sql data
begin
    declare l_id_proceso_giro int;
    
    call insert_proceso_giro(p_id_proceso, p_moneda, p_tasa, l_id_proceso_giro);
    call insert_giro_pais(l_id_proceso_giro);
    call insert_cuota_sag_partes_pais(l_id_proceso_giro);
end;
//

create 
-- definer = jnavarro 
procedure insert_proceso_giro(
    p_id_proceso int,
    p_moneda_giro int,
    p_tasa decimal(5,3),
    out p_id_proceso_giro int
)
modifies sql data
begin
    declare l_simulacion int;
    declare l_id_proceso_giro int;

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
           id_proceso_avaluo,
           tipo,
           tipo_simulacion,
           es_final,
           descripcion,
           fecha_creacion,
           fecha_proceso,
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           piso_ref,
           monto_uf,
           semestre_uf,
           moneda_giro,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           exencion_plenos_derechos,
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
           id_catastro,
           id, -- p_id_proceso_base
           tipo,
           tipo_simulacion,
           0,         -- es_final
           descripcion,
           now(),
           sysdate(), -- revisar esto!
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           piso_ref,
           monto_uf,
           semestre_uf,
           coalesce(p_moneda_giro, moneda_giro),
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           exencion_plenos_derechos,
           procesa_solo_setup,
           procesa_solo_sne,
           usa_parametros_terreno,
           calcula_factor_frente_fondo,
           calcula_avaluo_exento_habitacional,
           calcula_cuota_comparacion,
           ano_depreciacion
      from proceso
     where id = p_id_proceso;

    set p_id_proceso_giro = last_insert_id();
    
    insert into proceso_tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           tasa)
    select p_id_proceso_giro,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           case when tasa > 0 then p_tasa else 0 end
      from proceso_tasa
     -- where id_proceso = p_id_parametros;
     where id_proceso = p_id_proceso;

    insert into proceso_tasa_2(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2,
           es_final)
    select p_id_proceso_giro,
           cod_comuna,
           cod_destino,
           avaluo1,
           case when tasa1 > 0 then p_tasa else 0 end,
           avaluo2,
           case when tasa2 > 0 then p_tasa else 0 end,
           es_final
      from proceso_tasa_2
     where id_proceso = p_id_proceso;
end;
//

delimiter ;
