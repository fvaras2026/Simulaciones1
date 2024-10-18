create or replace package avl_calculo.calculo_construccion_pkg as
    COD_COEF_DEPRECIACION constant varchar2(5) := 'DEPRE';
    COD_COEF_DISTANCIA_CAMINO constant varchar2(5) := 'DCMNO';

    function usa_avaluo_construccion(
        p_id_calculo integer 
    ) return integer;

    procedure calcula_avaluo_construccion(
        p_id_calculo integer 
    );

    procedure do_calcula_avaluo_construccion(
        p_id_calculo integer 
    );
end calculo_construccion_pkg;
/
