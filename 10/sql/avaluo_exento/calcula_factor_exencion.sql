delimiter ;
drop procedure if exists reavaluo.calcula_factor_exencion;

delimiter //
create 
-- definer = jnavarro 
procedure reavaluo.calcula_factor_exencion(
    p_id_simulacion int
) modifies sql data
begin
    -- Calculo de factores de exencion: factor_exencion1, factor_exencion2, factor_exencion_particular
    -- (factor_exencion es una columna calculada)

    -- correccion de exencion DFL/2 para predios no habitacionales
    update reavaluo.sim_predio p
      join reavaluo.exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
       set p.cod_exencion1 = null,
           p.factor_exencion1 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_destino <> 'H';

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 1/8 finalizado');
    commit;

    update reavaluo.sim_predio p
      join reavaluo.exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
       set p.cod_exencion2 = null,
           p.factor_exencion2 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_destino <> 'H';

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 2/8 finalizado');
    commit;

    -- exencion por codigos de exencion
    update reavaluo.sim_predio p
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
      join reavaluo.eac 
            on eac.eac = s.eac
      left join reavaluo.exencion e1 
            on e1.cod_exencion = p.cod_exencion1
           and (p.ano_exencion1 is null or p.ano_exencion1 >= eac.ano) 
      left join reavaluo.exencion e2 
            on e2.cod_exencion = p.cod_exencion2
           and (p.ano_exencion2 is null or p.ano_exencion2 >= eac.ano) 
       set p.factor_exencion1 = coalesce(e1.factor, 0),
           p.factor_exencion2 = coalesce(e2.factor, 0)
     where p.id_simulacion = p_id_simulacion;
    
    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 3/8 finalizado');
    commit;

    -- exencion especial para DFL/2, exencion 1
    update reavaluo.sim_predio p
      join reavaluo.exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
      join reavaluo.eac 
            on eac.eac = s.eac
       set p.factor_exencion1 = (p.avaluo_lineas_terreno * 500 / p.superficie_agregada + p.avaluo_lineas_construccion)
                                * 50 
                                / p.avaluo_total 
                                / 100 -- valor es %
     where p.id_simulacion = p_id_simulacion
       and p.ano_exencion1 >= eac.ano
       and p.superficie_agregada > 500;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 4/8 finalizado');
    commit;

    -- exencion factor especial para DFL/2, exencion 1
    update reavaluo.sim_predio p
      join reavaluo.exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
      join reavaluo.eac 
            on eac.eac = s.eac
      join reavaluo.dfl2 d
            on d.id_simulacion = p_id_simulacion
           and d.rol = p.rol 
       set p.factor_exencion1 = p.factor_exencion1 * d.fraccion_dfl2
     where p.id_simulacion = p_id_simulacion
       and p.ano_exencion1 >= eac.ano;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 5/8 finalizado');
    commit;
    
    -- exencion especial para DFL/2, exencion 2
    update reavaluo.sim_predio p
      join reavaluo.exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
      join reavaluo.eac 
            on eac.eac = s.eac
       set p.factor_exencion2 = (p.avaluo_lineas_terreno * 500 / p.superficie_agregada + p.avaluo_lineas_construccion)
                                * 50 
                                / p.avaluo_total 
                                / 100 -- valor es %
     where p.id_simulacion = p_id_simulacion
       and p.ano_exencion2 >= eac.ano
       and p.superficie_agregada > 500;
    
    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 6/8 finalizado');
    commit;

    -- exencion factor especial para DFL/2, exencion 1
    update reavaluo.sim_predio p
      join reavaluo.exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
      join reavaluo.simulacion s
            on s.id = p_id_simulacion
      join reavaluo.eac 
            on eac.eac = s.eac
      join reavaluo.dfl2 d
            on d.id_simulacion = p_id_simulacion
           and d.rol = p.rol 
       set p.factor_exencion2 = p.factor_exencion2 * d.fraccion_dfl2
     where p.id_simulacion = p_id_simulacion
       and p.ano_exencion2 >= eac.ano;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 7/8 finalizado');
    commit;
    
    -- exencion configurada
    update reavaluo.sim_predio p
      join reavaluo.exencion_predio e 
            on e.id_simulacion = p_id_simulacion
           and e.rol = p.rol 
       set p.cod_exencion_particular = e.cod_exencion,
           p.factor_exencion_particular = e.factor_exencion
     where p.id_simulacion = p_id_simulacion;    

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 8/8 finalizado');
    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion() finalizado');
    commit;
end;
//

delimiter ;

/*
prueba:
    call calcula_factor_exencion('14', 0);
*/
