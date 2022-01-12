delimiter ;
drop procedure if exists elimina_simulacion;

delimiter //
create 
-- definer = jnavarro
procedure elimina_simulacion(
    p_id_simulacion int
) modifies sql data
begin
    delete from sim_contribucion where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: sim_contribucion eliminado');
    commit;
    
    delete from sim_predio_compuesto where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: sim_predio_compuesto eliminado');
    commit;
    
    delete from sim_participacion_bien_comun where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: sim_participacion_bien_comun eliminado');
    commit;
    
    delete from sim_linea where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: sim_linea eliminado');
    commit;
    
    delete from sim_predio where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: sim_predio eliminado');
    commit;
    
    delete from tasa_comuna where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: tasa_comuna eliminado');
    commit;
    
    delete from factor_superficie where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: factor_superficie eliminado');
    commit;
    
    delete from datos_linea_terreno where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: datos_linea_terreno eliminado');
    commit;
    
    delete from factor_frente_fondo where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: factor_frente_fondo eliminado');
    commit;
    
    delete from factor_comercial where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: factor_comercial eliminado');
    commit;
    
    delete from factor_avaluo_global where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: factor_avaluo_global eliminado');
    commit;
    
    delete from factor_altura where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: factor_altura eliminado');
    commit;
    
    -- delete from sobretasa_predio where id_simulacion = p_id_simulacion;
    -- insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: sobretasa_predio eliminado');
    -- commit;
    
    delete from exencion_predio where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: exencion_predio eliminado');
    commit;
    
    delete from calidad_linea where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: calidad_linea eliminado');
    commit;
    
    delete from mapeo_clase_calidad where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: mapeo_clase_calidad eliminado');
    commit;
    
    delete from calidad where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: calidad eliminado');
    commit;
    
    delete from clase where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: clase eliminado');
    commit;
    
    delete from comuna_grupo_comunal where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: comuna_grupo_comunal eliminado');
    commit;
    
    delete from grupo_comunal where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: grupo_comunal eliminado');
    commit;
    
    delete from area_homogenea where id_simulacion = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: area_homogenea eliminado');
    commit;
    
    delete from simulacion where id = p_id_simulacion;
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'elimina_simulacion: simulacion eliminado');
    commit;
end;
//

delimiter ;
