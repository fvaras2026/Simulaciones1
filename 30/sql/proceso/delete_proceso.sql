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
    -- delete from contribucion where id_proceso = p_id_proceso;
    commit;
    
    delete from bien_comun where id_proceso = p_id_proceso;
    commit;
    
    delete from linea_avaluo where id_proceso = p_id_proceso;
    commit;
    
    delete from linea_construccion where id_proceso = p_id_proceso;
    commit;
    
    delete from linea_terreno where id_proceso = p_id_proceso;
    commit;
    
    delete from linea_factor where id_proceso = p_id_proceso;
    commit;
    
    delete from linea_param where id_proceso = p_id_proceso;
    commit;
    
    delete from linea where id_proceso = p_id_proceso;
    commit;
    
    delete from predio_param where id_proceso = p_id_proceso;
    commit;
    
    delete from predio where id_proceso = p_id_proceso;
    commit;
    
    delete from factor_superficie where id_proceso = p_id_proceso;
    commit;
    
    delete from datos_linea_terreno where id_proceso = p_id_proceso;
    commit;
    
    delete from factor_frente_fondo where id_proceso = p_id_proceso;
    commit;
    
    delete from factor_comercial where id_proceso = p_id_proceso;
    commit;
    
    -- delete from factor_avaluo_global where id_proceso = p_id_proceso;
    -- commit;
    
    delete from factor_altura where id_proceso = p_id_proceso;
    commit;
    
    -- delete from sobretasa_predio where id_proceso = p_id_proceso;
    -- insert into log(id_proceso, texto) values(p_id_proceso, 'delete_simulacion: sobretasa_predio eliminado');
    -- commit;
    
    delete from exencion_predio where id_proceso = p_id_proceso;
    commit;
    
    delete from calidad_linea where id_proceso = p_id_proceso;
    commit;
    
    delete from mapeo_clase_calidad where id_proceso = p_id_proceso;
    commit;
    
    delete from calidad_pesos where id_proceso = p_id_proceso;
    commit;
    
    delete from calidad_uf where id_proceso = p_id_proceso;
    commit;
    
    delete from clase where id_proceso = p_id_proceso;
    commit;
    
    delete from comuna_grupo_comunal where id_proceso = p_id_proceso;
    commit;
    
    delete from grupo_comunal where id_proceso = p_id_proceso;
    commit;
    
    delete from area_homogenea where id_proceso = p_id_proceso;
    commit;
    
    delete from proceso_tasa where id_proceso = p_id_proceso;
    delete from proceso where id = p_id_proceso;
    commit;
end;
//

delimiter ;
