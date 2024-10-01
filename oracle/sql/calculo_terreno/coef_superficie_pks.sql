create or replace package avl_calculo.coef_superficie_pkg as
    function usa_coeficiente_superficie(
        p_id_calculo integer 
    ) return integer;
    
    procedure calcula_coeficiente_superficie(
        p_id_calculo integer
    );
    
    procedure do_calcula_coeficiente_superficie(
        p_id_calculo integer
    );
end coef_superficie_pkg;
/
