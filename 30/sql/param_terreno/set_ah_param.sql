use avaluo30;

delimiter ;
drop procedure if exists avaluo30.set_ah_param;

delimiter //
create 
-- definer = jnavarro 
procedure set_ah_param(
    p_id_proceso int
)
modifies sql data
begin
    delete from av30_param_terreno.area_homogenea
     where id_proceso = -1;

    insert into av30_param_terreno.area_homogenea(
           id_proceso,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_pesos
    )
    select -1,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_pesos
     from av30_param_terreno.area_homogenea
    where id_proceso = p_id_proceso;
end;
//

-- TODO: programar funcion que compare parametros de AH de 2 procesos,
--       debe retornar:
--            proc 1: m registros, proc 2: n registros (en caso de diferencia)
--            m registros iguales, n diferencias
delimiter ;
