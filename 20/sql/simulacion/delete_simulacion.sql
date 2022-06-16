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
    delete from contribucion where id_simulacion = p_id_simulacion;
    commit;
    
    delete from bien_comun where id_simulacion = p_id_simulacion;
    commit;
    
    delete from linea where id_simulacion = p_id_simulacion;
    commit;
    
    delete from predio where id_simulacion = p_id_simulacion;
    commit;
    
    delete from tasa_comuna where id_simulacion = p_id_simulacion;
    commit;
    
    delete from factor_superficie where id_simulacion = p_id_simulacion;
    commit;
    
    delete from datos_linea_terreno where id_simulacion = p_id_simulacion;
    commit;
    
    delete from factor_frente_fondo where id_simulacion = p_id_simulacion;
    commit;
    
    delete from factor_comercial where id_simulacion = p_id_simulacion;
    commit;
    
    delete from factor_avaluo_global where id_simulacion = p_id_simulacion;
    commit;
    
    delete from factor_altura where id_simulacion = p_id_simulacion;
    commit;
    
    -- delete from sobretasa_predio where id_simulacion = p_id_simulacion;
    -- insert into log(id_simulacion, texto) values(p_id_simulacion, 'delete_simulacion: sobretasa_predio eliminado');
    -- commit;
    
    delete from exencion_predio where id_simulacion = p_id_simulacion;
    commit;
    
    delete from calidad_linea where id_simulacion = p_id_simulacion;
    commit;
    
    delete from mapeo_clase_calidad where id_simulacion = p_id_simulacion;
    commit;
    
    delete from calidad where id_simulacion = p_id_simulacion;
    commit;
    
    delete from clase where id_simulacion = p_id_simulacion;
    commit;
    
    delete from comuna_grupo_comunal where id_simulacion = p_id_simulacion;
    commit;
    
    delete from grupo_comunal where id_simulacion = p_id_simulacion;
    commit;
    
    delete from area_homogenea where id_simulacion = p_id_simulacion;
    commit;
    
    delete from simulacion where id = p_id_simulacion;
    commit;
end;
//

delimiter ;
