create or replace package avl_calculo.calculo_pkg as
    procedure calcula(
        p_id_proceso integer, 
        p_id_parametros integer default null,
        p_descripcion varchar2 default null,
        p_fecha_creacion date default sysdate,
        p_es_simulacion integer default 0);

    procedure insert_calculo(
        p_id_proceso integer, 
        p_id_calculo out integer,
        p_id_parametros integer default null,
        p_descripcion varchar2 default null,
        p_fecha_creacion date default sysdate,
        p_es_simulacion integer default 0);
end calculo_pkg;
/
