create or replace package avl_param.param_predios_pkg as

    procedure crea_param_predios(
        p_nombre varchar2,
        p_id_reavaluo int default null,
        p_id_proceso int default null,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1,
        p_desde_predio_o_rol varchar2 default 'P', -- P: predio, R: rol
        p_completa_bc_hijos int default 1
    );

    procedure crea_param_predios_proceso(
        p_id_reavaluo int default null,
        p_id_proceso int default null,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

    procedure crea_param_predios_confirmados(
        p_id_proceso int default null,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

    procedure crea_param_predios_descartados(
        p_id_proceso int default null,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

    procedure crea_param_predios_sin_sobretasa(
        p_id_proceso int default null,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

    procedure crea_param_ubicacion(
        p_id_proceso int default null,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

end param_predios_pkg;
/

grant execute on avl_param.param_predios_pkg to avl_calculo;
grant execute on avl_param.param_predios_pkg to avl_proceso;