create or replace package avl_proceso.pro_reavaluo as
    procedure crea_proceso_reavaluo(p_ano integer, p_cod_serie varchar2);
    procedure insert_proceso(p_ano integer, p_cod_serie varchar2);
    procedure insert_predios(p_ano integer, p_cod_serie varchar2);
    procedure insert_lineas(p_ano integer, p_cod_serie varchar2);
end pro_reavaluo;
/
