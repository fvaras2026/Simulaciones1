create or replace package avl_param.crea_param_pkg as

    procedure activa_param_compuesto(
        p_id_param int
    );

    procedure crea_cabecera_param_compuesto(
        p_nombre varchar2,
        p_id_reavaluo int default null,
        p_id_proceso int default null,
        p_id_ref int default null,
        p_tipo_moneda_montos varchar2 default null,
        p_moneda_montos int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1,
        p_id_param out int
    );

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

    procedure get_parametros_activos(
        p_id_proceso int,
        p_id_parametros out int,
        p_descripcion varchar2 default null
    );

end crea_param_pkg;
/

grant execute on avl_param.crea_param_pkg to avl_calculo;
grant execute on avl_param.crea_param_pkg to avl_proceso;