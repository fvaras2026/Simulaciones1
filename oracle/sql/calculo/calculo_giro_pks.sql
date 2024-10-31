create or replace package avl_calculo.calculo_giro_pkg as

    procedure calcula_cuota_base(
        p_id_calculo integer 
    );

    procedure calcula_cuota_sin_alza_gradual(
        p_id_calculo integer 
    );

end calculo_giro_pkg;
/
