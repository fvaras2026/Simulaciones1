create or replace package avl_param.crea_param_pkg as

    procedure crea_cabecera_param_compuesto(
        p_id_proceso integer,
        p_nombre varchar2,
        p_id_ref integer default null,
        p_descripcion varchar2 default null,
        p_set_activo integer default 1,
        p_id_param out integer
    );

    procedure crea_param_predios_proceso(
        p_id_proceso integer,
        p_id_ref integer default null,
        p_descripcion varchar2 default null,
        p_set_activo integer default 1
    );

    procedure crea_param_predios_confirmados(
        p_id_proceso integer,
        p_id_ref integer default null,
        p_descripcion varchar2 default null,
        p_set_activo integer default 1
    );

end crea_param_pkg;
/
