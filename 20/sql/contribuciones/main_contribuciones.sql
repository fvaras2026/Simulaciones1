use avaluo20;

delimiter ;
drop procedure if exists main_contribuciones;
drop procedure if exists main_contribuciones_proceso;
drop procedure if exists main_contribuciones_tasa;

delimiter //
create 
-- definer = jnavarro 
procedure main_contribuciones(
    p_id_proceso_base int,
    p_tasa decimal(5,3)
)
modifies sql data
begin
    declare l_id_proceso int;
    
    call main_contribuciones_proceso(p_id_proceso_base, l_id_proceso);
    call main_contribuciones_tasa(p_id_proceso_base, l_id_proceso, p_tasa);
    call insert_contribuciones_pais(l_id_proceso);
end;
//

create 
-- definer = jnavarro 
procedure main_contribuciones_proceso(
    p_id_proceso_base int,
    out p_id_proceso int
)
modifies sql data
begin
    declare l_simulacion int;
    declare l_id_proceso int;

    select coalesce(max(s.simulacion), 0) + 1
      into l_simulacion
      from proceso s
      join eac_operacion e
            on e.eac = s.eac
     where s.simulacion < 98;	-- TODO: parametrizar el 98!!!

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
           factor_linea_terreno,
           factor_linea_construccion,
           piso_ref,
           uf,
           semestre_uf,
           moneda,
           moneda_construccion,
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
           id_catastro,
           id, -- p_id_proceso_base
           tipo,
           tipo_simulacion,
           0,         -- es_final
           descripcion,
           now(),
           sysdate(), -- revisar esto!
           cuota_base_minima,
           factor_linea_terreno,
           factor_linea_construccion,
           piso_ref,
           uf,
           semestre_uf,
           moneda,
           moneda_construccion,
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

    set p_id_proceso = last_insert_id();
end;
//

create 
-- definer = jnavarro 
procedure main_contribuciones_tasa(
    p_id_proceso_base int,
    p_id_proceso int,
    p_tasa decimal(5,3)
)
modifies sql data
begin
    declare l_id_proceso int;
    
    insert into proceso_tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           tasa)
    select p_id_proceso,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           case when tasa > 0 then p_tasa else 0 end
      from proceso_tasa
     -- where id_proceso = p_id_parametros;
     where id_proceso = p_id_proceso_base;

    insert into proceso_tasa_2(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2,
           es_final)
    select p_id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           case when tasa1 > 0 then p_tasa else 0 end,
           avaluo2,
           case when tasa2 > 0 then p_tasa else 0 end,
           es_final
      from proceso_tasa_2
     where id_proceso = p_id_proceso_base;
end;
//

delimiter ;
