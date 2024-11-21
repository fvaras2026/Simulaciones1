create or replace package avl_param.crea_param_terreno_pkg as

    procedure crea_param_datos_terreno_predio(
        p_id_proceso integer,
        p_id_ref integer default null,
        p_descripcion varchar2 default null,
        p_set_activo integer default 1
    );

end crea_param_terreno_pkg;
/
