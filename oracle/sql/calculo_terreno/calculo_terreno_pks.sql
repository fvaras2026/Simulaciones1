create or replace package avl_calculo.calculo_terreno_pkg as
    function usa_avaluo_terreno(
        p_id_calculo integer 
    ) return integer;

    procedure calcula_avaluo_terreno(
        p_id_calculo integer 
    );

    procedure do_calcula_avaluo_terreno(
        p_id_calculo integer 
    );
end calculo_terreno_pkg;
/
