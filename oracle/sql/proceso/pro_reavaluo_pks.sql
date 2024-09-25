create or replace package avl_proceso.pro_reavaluo as
    procedure crea_proceso_reavaluo(p_ano integer, p_cod_serie varchar2);
    procedure insert_bienes_comunes(p_id_proceso integer);
    procedure insert_lineas(p_id_proceso integer);
    procedure insert_predios(p_id_proceso integer);
    procedure insert_proceso(p_ano integer, p_cod_serie varchar2, p_id_proceso out integer);
end pro_reavaluo;
/
