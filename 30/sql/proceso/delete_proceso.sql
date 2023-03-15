use avaluo30;

delimiter ;
drop procedure if exists avaluo30.delete_proceso;

delimiter //
create 
-- definer = jnavarro
procedure delete_proceso(
    p_id_proceso int
) modifies sql data
begin
    delete from av30_catastro.cuota where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_catastro.giro where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_catastro.bien_comun where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_catastro.linea where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_catastro.predio where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.cuota_semestral where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.cuota_sag where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.cuota_base where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.linea_avaluo where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.linea_construccion where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.linea_terreno where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.linea_factor where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.linea where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_avaluo_exento where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_exencion_comuna where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_exencion_destino where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_exencion_factor where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_exencion_partes where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_exencion_plena where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_avaluo where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_avaluo_bc where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_avaluo_partes where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_avaluo_lineas where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_terreno.factor_superficie where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_terreno.datos_linea where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_terreno.factor_frente_fondo where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_construccion.factor_comercial where id_proceso = p_id_proceso;
    commit;
    
    -- delete from factor_avaluo_global where id_proceso = p_id_proceso;
    -- commit;
    
    delete from av30_param_terreno.factor_altura where id_proceso = p_id_proceso;
    commit;
    
    -- delete from sobretasa_predio where id_proceso = p_id_proceso;
    -- insert into log(id_proceso, texto) values(p_id_proceso, 'delete_simulacion: sobretasa_predio eliminado');
    -- commit;
    
    delete from av30_param_construccion.calidad_linea where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_construccion.cambio_clase_calidad where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_construccion.calidad where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_construccion.clase where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_construccion.comuna_grupo_comunas where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_terreno.frente where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_construccion.grupo_comunas where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_terreno.area_homogenea where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_param_giro.tasa where id_proceso = p_id_proceso;
    delete from av30_param_giro.tasas where id_proceso = p_id_proceso;

    delete from av30_param_giro.sin_sobretasa where id_proceso = p_id_proceso;

    delete from av30_param_predio.sne where id_proceso = p_id_proceso;

    delete from av30_param_predio.ubicacion where id_proceso = p_id_proceso;
    delete from ubicacion_ah where id_proceso = p_id_proceso;

    delete from av30_proceso.eac_base where id_proceso = p_id_proceso;
    delete from av30_proceso.proceso where id = p_id_proceso;
    commit;
end;
//

delimiter ;
