create or replace package avl_calculo.calculo_avaluo_pkg as
    procedure calcula_avaluo(
        p_id_calculo integer 
    );
    procedure calcula_avaluo_bienes_comunes(
        p_id_calculo integer 
    );
    procedure calcula_avaluo_hijos(
        p_id_calculo integer 
    );
    procedure calcula_avaluo_lineas(
        p_id_calculo integer 
    );
    procedure calcula_avaluo_total(
        p_id_calculo integer 
    );
end calculo_avaluo_pkg;
/
