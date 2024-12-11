create or replace package avl_proceso.reavaluo_pkg as

    procedure crea_proceso_reavaluo(
        p_ano int, 
        p_cod_serie varchar2,
        p_importa_predios int default 0
    );

    procedure insert_bienes_comunes(
        p_id_proceso int
    );

    procedure insert_lineas(
        p_id_proceso int
    );

    procedure insert_predios(
        p_id_proceso int
    );

    procedure insert_giro(
        p_id_proceso int
    );

    procedure insert_proceso(
        p_ano int, 
        p_cod_serie varchar2, 
        p_importa_predios int,
        p_id_proceso out int
    );

end reavaluo_pkg;
/
