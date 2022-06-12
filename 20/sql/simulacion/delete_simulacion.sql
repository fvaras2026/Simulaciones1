use avaluo20;

delimiter ;
drop procedure if exists delete_simulacion;

delimiter //
create 
-- definer = jnavarro
procedure delete_simulacion(
    p_id_simulacion int
) modifies sql data
begin
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from contribucion');
    delete from contribucion where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from contribucion');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from bien_comun');
    delete from bien_comun where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from contribucion');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from linea');
    delete from linea where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from linea');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from predio');
    delete from predio where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from predio');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from tasa_comuna');
    delete from tasa_comuna where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from tasa_comuna');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_superficie');
    delete from factor_superficie where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_superficie');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from datos_linea_terreno');
    delete from datos_linea_terreno where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from datos_linea_terreno');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_frente_fondo');
    delete from factor_frente_fondo where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_frente_fondo');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_comercial');
    delete from factor_comercial where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_comercial');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_avaluo_global');
    delete from factor_avaluo_global where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_avaluo_global');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_altura');
    delete from factor_altura where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from factor_altura');
    commit;
    
    -- delete from sobretasa_predio where id_simulacion = p_id_simulacion;
    -- insert into log(id_simulacion, texto) values(p_id_simulacion, 'delete_simulacion: sobretasa_predio eliminado');
    -- commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from exencion_predio');
    delete from exencion_predio where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from exencion_predio');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from calidad_linea');
    delete from calidad_linea where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from calidad_linea');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from mapeo_clase_calidad');
    delete from mapeo_clase_calidad where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from mapeo_clase_calidad');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from calidad');
    delete from calidad where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from calidad');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from clase');
    delete from clase where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from clase');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from comuna_grupo_comunal');
    delete from comuna_grupo_comunal where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from comuna_grupo_comunal');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from grupo_comunal');
    delete from grupo_comunal where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from grupo_comunal');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from area_homogenea');
    delete from area_homogenea where id_simulacion = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from area_homogenea');
    commit;
    
    call inicia_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from simulacion');
    delete from simulacion where id = p_id_simulacion;
    call cierra_tarea(p_id_simulacion, '0', 'delete_simulacion, delete from simulacion');
    commit;
end;
//

delimiter ;
