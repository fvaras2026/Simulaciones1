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
    call calcula_cuota_base_pais(l_id_proceso_giro);
    call calcula_cuota_sag_pais(l_id_proceso_giro);
    call calcula_cuota_final_pais(l_id_proceso_giro);
end;
//

create 
-- definer = jnavarro 
procedure insert_proceso_giro(
    p_id_proceso int,
    p_moneda_simulacion int,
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

    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_catastro,
           id_avaluo,
           tipo,
           tipo_simulacion,
           es_final,
           descripcion,
           fecha_proceso,
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           beneficio_casa_patronal,
           piso_ref,
           monto_uf,
           moneda_terreno,
           moneda_construccion,
           moneda_simulacion,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           exencion_plenos_derechos,
           usa_datos_catastro,
           calcula_factor_frente_fondo,
           calcula_factor_rebaja_camino,
           calcula_montos_exencion,
           calcula_contribuciones,
           ano_depreciacion
    )
    select 
           eac,
           l_simulacion,
           id_catastro,
           id, -- p_id_proceso_base
           tipo,
           tipo_simulacion,
           0,         -- es_final
           descripcion,
           sysdate(), -- revisar esto!
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           beneficio_casa_patronal,
           piso_ref,
           monto_uf,
           moneda_terreno,
           moneda_construccion,
           coalesce(p_moneda_simulacion, moneda_simulacion),
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           exencion_plenos_derechos,
           usa_datos_catastro,
           calcula_factor_frente_fondo,
           calcula_factor_rebaja_camino,
           calcula_montos_exencion,
           calcula_contribuciones,
           ano_depreciacion
      from av30_proceso.proceso
     where id = p_id_proceso;

    set p_id_proceso_giro = last_insert_id();
    
    insert into av30_param_giro.tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           tasa)
    select p_id_proceso_giro,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           case when tasa > 0 and coalesce(cod_destino, '_') <> 'H' then p_tasa else tasa end
      from av30_param_giro.tasa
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
           descripcion)
    select p1.id_proceso,
           p1.cod_comuna,
           p1.cod_destino,
           p1.desde_avaluo avaluo1,
           p1.tasa tasa1,
           p1.hasta_avaluo avaluo2,
           p2.tasa tasa2,
           p1.descripcion
      from proceso_tasa p1
      left join proceso_tasa p2
            on p2.id_proceso = p1.id_proceso
           and coalesce(p2.cod_comuna, '_') = coalesce(p1.cod_comuna, '_')
           and coalesce(p2.cod_destino, '_') = coalesce(p1.cod_destino, '_')
           and p2.desde_avaluo = p1.hasta_avaluo
     where p1.id_proceso = p_id_proceso
       and (p1.hasta_avaluo is null or p1.tasa > 0)                 -- descarta tramo habitacional con tasa 0
       and (p1.cod_destino is null or p1.hasta_avaluo is not null); -- descarta tramo habitacional max

end;
//

delimiter ;
