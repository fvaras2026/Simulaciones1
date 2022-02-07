delimiter ;
drop procedure if exists calcula_factor_exencion;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_exencion(
    p_id_simulacion int
) modifies sql data
begin
    -- Calculo de factores de exencion: factor_exencion1, factor_exencion2, factor_exencion_particular
    -- (factor_exencion es una columna calculada)

    -- exencion por codigos de exencion
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac 
            on eac.eac = s.eac
      left join exencion e1 
            on e1.cod_exencion = p.cod_exencion1
           and (p.ano_exencion1 is null or p.ano_exencion1 >= eac.ano) 
      left join exencion e2 
            on e2.cod_exencion = p.cod_exencion2
           and (p.ano_exencion2 is null or p.ano_exencion2 >= eac.ano) 
       set p.factor_exencion1 = coalesce(e1.factor, 0),
           p.factor_exencion2 = coalesce(e2.factor, 0)
     where p.id_simulacion = p_id_simulacion;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 1/4 finalizado');
    commit;

    -- exencion especial para DFL/2, exencion 1
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac 
            on eac.eac = s.eac
       set p.factor_exencion1 = (p.avaluo_lineas_terreno * 500 / p.superficie_agregada + p.avaluo_lineas_construccion)
                                * 50 
                                / p.avaluo_total 
                                / 100 -- valor es %
     where p.id_simulacion = p_id_simulacion
       and p.cod_exencion1 in ('703', '704', '705', '706')
       and p.ano_exencion1 >= eac.ano
       and p.superficie_agregada > 500;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 2/4 finalizado');
    commit;

    -- exencion especial para DFL/2, exencion 2
    update sim_predio p
      join simulacion s
            on s.id = p_id_simulacion
      join eac 
            on eac.eac = s.eac
       set p.factor_exencion2 = (p.avaluo_lineas_terreno * 500 / p.superficie_agregada + p.avaluo_lineas_construccion)
                                * 50 
                                / p.avaluo_total 
                                / 100 -- valor es %
     where p.id_simulacion = p_id_simulacion
       and p.cod_exencion2 in ('703', '704', '705', '706')
       and p.ano_exencion2 >= eac.ano
       and p.superficie_agregada > 500;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 2/4 finalizado');
    commit;

    -- exencion configurada
    update sim_predio p
      join exencion_predio e 
            on e.id_simulacion = p_id_simulacion
           and e.rol = p.rol 
       set p.cod_exencion_particular = e.cod_exencion,
           p.factor_exencion_particular = e.factor_exencion
     where p.id_simulacion = p_id_simulacion;    

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 4/4 finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion() finalizado');
    commit;
end;
//

delimiter ;

/*
prueba:
    call calcula_factor_exencion('14', 0);
*/
