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
           es_final,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2,
           descripcion)
    select p1.id_proceso,
           p1.cod_comuna,
           p1.cod_destino,
           p1.es_final,
           p1.desde_avaluo avaluo1,
           p1.tasa tasa1,
           p1.hasta_avaluo avaluo2,
           p2.tasa tasa2,
           p1.descripcion
      from proceso_tasa p1
      left join proceso_tasa p2
            on p2.id_proceso = p1.id_proceso
           and p2.es_final = 1
           and coalesce(p2.cod_comuna, '_') = coalesce(p1.cod_comuna, '_')
           and coalesce(p2.cod_destino, '_') = coalesce(p1.cod_destino, '_')
           and p2.desde_avaluo = p1.hasta_avaluo
     where p1.id_proceso = p_id_proceso
       and p1.es_final = 1 
       and (p1.hasta_avaluo is null or p1.tasa > 0)                 -- descarta tramo habitacional con tasa 0
       and (p1.cod_destino is null or p1.hasta_avaluo is not null); -- descarta tramo habitacional max

end;
//

delimiter ;
