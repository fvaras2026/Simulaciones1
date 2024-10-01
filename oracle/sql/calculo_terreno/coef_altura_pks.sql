create or replace package avl_calculo.coef_altura_pkg as
    function usa_coeficiente_altura(
        p_id_calculo integer 
    ) return integer;
    
    procedure calcula_coeficiente_altura(
        p_id_calculo integer
    );
    
    procedure do_calcula_coeficiente_altura(
        p_id_calculo integer
    );
end coef_altura_pkg;
/
