create or replace package avl_calculo.coef_depreciacion_pkg as
    function usa_coeficiente_depreciacion(
        p_id_calculo integer 
    ) return integer;
    
    procedure calcula_coeficiente_depreciacion(
        p_id_calculo integer
    );
    
    procedure do_calcula_coeficiente_depreciacion(
        p_id_calculo integer
    );
end coef_depreciacion_pkg;
/
