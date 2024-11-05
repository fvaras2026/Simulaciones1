create or replace package avl_calculo.calculo_giro_pkg as

    procedure calcula_cuota_base(
        p_id_calculo integer 
    );

    procedure calcula_cuota_sin_alza_gradual(
        p_id_calculo integer 
    );

    procedure calcula_cuota_neta(
        p_id_calculo integer 
    );

    procedure calcula_cuota_adicional_025(
        p_id_calculo integer 
    );

    procedure calcula_sobretasa(
        p_id_calculo integer 
    );

    procedure genera_cuotas_semestrales(
        p_id_calculo integer 
    );

end calculo_giro_pkg;
/
