delimiter ;
drop procedure if exists calcula_factor_exencion;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_exencion(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calculo de factores de exencion: factor_exencion1, factor_exencion2, factor_exencion_particular
    -- (factor_exencion es una columna calculada)

    -- exencion por codigos de exencion
    update sim_predio p
      join eac 
            on eac.eac = p_eac
      left join exencion e1 
            on e1.cod_exencion = p.cod_exencion1
           and (p.ano_exencion1 is null or p.ano_exencion1 >= eac.ano) 
      left join exencion e2 
            on e2.cod_exencion = p.cod_exencion2
           and (p.ano_exencion2 is null or p.ano_exencion2 >= eac.ano) 
       set p.factor_exencion1 = coalesce(e1.factor, 0),
           p.factor_exencion2 = coalesce(e2.factor, 0)
     where p.eac = p_eac
       and p.simulacion = p_simulacion;
    
    -- exencion configurada
    update sim_predio p
      join exencion_predio e 
            on e.eac = p_eac
           and e.simulacion = p_simulacion
           and e.rol = p.rol 
       set p.cod_exencion_particular = e.cod_exencion,
           p.factor_exencion_particular = e.factor_exencion
     where p.eac = p_eac
       and p.simulacion = p_simulacion;    
end;
//

delimiter ;

/*
prueba:
    call calcula_factor_exencion('14', 0);
*/
