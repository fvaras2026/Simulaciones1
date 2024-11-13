create or replace package avl_calculo.calculo_avaluo_exento_vigente_pkg as

    procedure calcula_avaluo_exento(
        p_id_calculo integer 
    );

    procedure calcula_exencion_coeficiente(
        p_id_calculo integer 
    );

    procedure calcula_exencion_comuna(
        p_id_calculo integer 
    );

    procedure calcula_exencion_destino(
        p_id_calculo integer 
    );

    procedure calcula_exencion_hijos(
        p_id_calculo integer 
    );

    procedure calcula_exencion_plenos_derechos(
        p_id_calculo integer 
    );

    procedure totaliza_avaluo_exento(
        p_id_calculo integer 
    );

    procedure calcula_cuota_sin_alza_gradual(
        p_id_calculo integer 
    );

    /* TODO: agregar calculo de exencion lineas (para agricola)
    procedure calcula_exencion_lineas(
        p_id_calculo integer 
    );
    */

end calculo_avaluo_exento_vigente_pkg;
/
