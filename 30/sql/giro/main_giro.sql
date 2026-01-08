use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_giro;
drop procedure if exists avaluo30.giro;
drop procedure if exists avaluo30.insert_proceso_giro;
drop procedure if exists avaluo30.main_giro;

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
    p_tasa1 decimal(5,3),
    p_tasa2 decimal(5,3),
    p_id_param_proceso int -- por ahora es param
)
modifies sql data
begin
    declare l_id_proceso_giro int;
    
    call insert_proceso_giro(p_id_proceso, p_moneda, p_tasa1, p_tasa2, p_id_param_proceso, l_id_proceso_giro);
    call calcula_giro(l_id_proceso_giro);
end;
//

create 
-- definer = jnavarro 
procedure insert_proceso_giro(
    p_id_proceso int,
    p_moneda_simulacion int,
    p_tasa1 decimal(5,3),
    p_tasa2 decimal(5,3),
    p_id_param_proceso int, -- por ahora es param
    out p_id_proceso_giro int
)
modifies sql data
begin
    declare l_simulacion int;

    select coalesce(max(s.simulacion), 0) + 1
      into l_simulacion
      from av30_proceso.proceso s
     where s.eac = '19'; -- por ahora en duro...

    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_catastro,
           id_avaluo,
           tipo,
           descripcion,
           fecha_proceso,
           cuota_base_minima,
           tasa_baja,
           tasa,
           id_param_proceso,
           id_param_bam,
           id_param_sne,
           id_param_sin_sobretasa,
           es_final
    )
    select 
           s.eac,
           l_simulacion,
           s.id_catastro,
           s.id, -- p_id_proceso_base
           s.tipo,
           s.descripcion,
           sysdate(), -- revisar esto!
           s.cuota_base_minima,
           p_tasa1,
           p_tasa2,
           coalesce(p_id_param_proceso, s.id_param_proceso),
           s.id_param_bam,
           s.id_param_sne,
           s.id_param_sin_sobretasa,
           0
      from av30_proceso.proceso s
     where s.id = p_id_proceso;

    set p_id_proceso_giro = last_insert_id();
    
    call avaluo30.registra_tasas_proceso(p_id_proceso_giro);
end;
//

create 
-- definer = jnavarro 
procedure calcula_giro(
    p_id_proceso int
)
modifies sql data
begin
    call calcula_cuota_base_pais(p_id_proceso);
    call calcula_cuota_sag_pais(p_id_proceso);
    call calcula_cuota_semestral_pais(p_id_proceso);
end;
//

delimiter ;
