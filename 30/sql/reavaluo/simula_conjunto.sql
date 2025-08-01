delimiter ;

drop procedure if exists avaluo30.sim_crea_conjunto_predios;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.sim_crea_conjunto_predios(
    p_nombre_parametros varchar(100),
    p_id_conjunto_predios mediumint,
    p_descripcion varchar(100),
    out p_id_proceso int
) modifies sql data
begin
    call avaluo30.sim_crea_proceso(
        p_nombre_parametros,
        0, -- por ahora, tasa 0 (no se esta usando)
        'catastro',
        'simulacion',
        p_descripcion,
        p_id_proceso
    );

    update av30_proceso.proceso 
       set id_conjunto_predios = p_id_conjunto_predios
     where id = p_id_proceso;
end;
//

-- TODO: agregar procedimiento para iniciar el conjunto, idealmente sin ciclo por comuna!

delimiter ;
