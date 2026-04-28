delimiter ;

drop procedure if exists avaluo30.insert_coeficientes_proceso;

delimiter //

create 
-- definer = jnavarro 
procedure avaluo30.insert_coeficientes_proceso(
    p_id_proceso int
)
modifies sql data
begin
    -- TODO: completar con otros coeficientes
    insert into av30_simulacion.uso_coeficientes (
           id_proceso,
           -- terreno
           altura,
           frente_fondo,
           guia_terreno,
           superficie,
           -- construccion
           condicion_especial_construccion,
           construccion_altura,
           corrector_comercial,
           guia_comercial,
           grupo_comunal
    ) values (
           p_id_proceso,
           -- terreno
           avaluo30.coeficiente_vigente(p_id_proceso, 'ALTRA', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'FREFO', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'GITER', '1'),
           coalesce(
               avaluo30.coeficiente_vigente(p_id_proceso, 'SUPER', 'tramos'),
               avaluo30.coeficiente_vigente(p_id_proceso, 'SUPER', 'tramos_generica'),
               avaluo30.coeficiente_vigente(p_id_proceso, 'SUPER', 'funcion')
               ),
           -- construccion
           avaluo30.coeficiente_vigente(p_id_proceso, 'CNDEC', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'COALT', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'CRCMR', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'GICMR', '1'),
           avaluo30.coeficiente_vigente(p_id_proceso, 'GRCMN', '1')
    );
end;
//

delimiter ;
