delimiter ;

drop procedure if exists avaluo30.crea_factor_pisos_tune_param;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.crea_factor_pisos_tune_param(
    p_num_pisos int,
    p_clase varchar(2),
    p_factor_1 decimal(5,2),
    p_factor_2 decimal(5,2),
    p_factor_3 decimal(5,2),
    p_factor_4 decimal(5,2),
    p_factor_5 decimal(5,2)
) modifies sql data
begin
    declare l_id_param_compuesto int;

    insert into av30_proceso.param_compuesto(
           nombre,
           fecha_creacion,
           eac,
           activo,
           descripcion
    ) values (
           'factor_pisos',
           now(),
           '19',
           1,
           'factor_pisos generado de manera random por optuna'
    );

    set l_id_param_compuesto := last_insert_id();

    insert into av30_param_construccion.factor_pisos(
        id_param,
        cod_clase,
        calidad,
        piso_desde,
        piso_hasta,
        factor
    ) values (
        l_id_param_compuesto,
        p_clase,
        1,
        p_num_pisos,
        p_num_pisos,
        p_factor_1
    );

    insert into av30_param_construccion.factor_pisos(
        id_param,
        cod_clase,
        calidad,
        piso_desde,
        piso_hasta,
        factor
    ) values (
        l_id_param_compuesto,
        p_clase,
        2,
        p_num_pisos,
        p_num_pisos,
        p_factor_2
    );

    insert into av30_param_construccion.factor_pisos(
        id_param,
        cod_clase,
        calidad,
        piso_desde,
        piso_hasta,
        factor
    ) values (
        l_id_param_compuesto,
        p_clase,
        3,
        p_num_pisos,
        p_num_pisos,
        p_factor_3
    );

    insert into av30_param_construccion.factor_pisos(
        id_param,
        cod_clase,
        calidad,
        piso_desde,
        piso_hasta,
        factor
    ) values (
        l_id_param_compuesto,
        p_clase,
        4,
        p_num_pisos,
        p_num_pisos,
        p_factor_4
    );

    insert into av30_param_construccion.factor_pisos(
        id_param,
        cod_clase,
        calidad,
        piso_desde,
        piso_hasta,
        factor
    ) values (
        l_id_param_compuesto,
        p_clase,
        5,
        p_num_pisos,
        p_num_pisos,
        p_factor_5
    );

    call avaluo30.activa_param_compuesto(l_id_param_compuesto);
end;
//

delimiter ;
