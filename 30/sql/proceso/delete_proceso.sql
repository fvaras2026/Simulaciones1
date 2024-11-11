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
    delete from av30_param_giro.tasas where id_proceso = p_id_proceso;

    delete from av30_simulacion.cuota_semestral where id_proceso = p_id_proceso;
    delete from av30_simulacion.cuota_base where id_proceso = p_id_proceso;
    delete from av30_simulacion.y_cuota_sag where id_proceso = p_id_proceso; -- tabla antigua, debe eliminarse
    commit;
    
    delete from av30_simulacion.linea_avaluo where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea_construccion where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea_terreno where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea_factor where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.predio_avaluo_exento where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_comuna where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_destino where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_factor where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_factores where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_partes where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_plena where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion.carta where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo_bc where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo_partes where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo_lineas where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_factor where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion_ext.predio_terreno where id_proceso = p_id_proceso;
    commit;
    
    delete from av30_simulacion_ext.simulacion_resumen where id_proceso = p_id_proceso;
    commit;

    delete av30_proceso.simulacion_sas
      from av30_proceso.simulacion_sas
      join av30_proceso.proceso s
            on s.eac = simulacion_sas.eac
           and s.simulacion = simulacion_sas.simulacion
     where s.id = p_id_proceso;
    commit;

    -- delete from av30_proceso.proceso where id = p_id_proceso;
    update av30_proceso.proceso set eliminado = 1 where id = p_id_proceso;
    commit;
end;
//

delimiter ;
