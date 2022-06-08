use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_exencion;
drop procedure if exists calcula_factor_exencion_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_exencion(
    p_id_simulacion int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_factor_exencion_comuna(p_id_simulacion, l_cod_comuna);

        commit;

    end loop;
    close l_cur_comuna;
end;
//


create 
-- definer = jnavarro 
procedure calcula_factor_exencion_comuna(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calculo de factores de exencion: factor_exencion1, factor_exencion2, factor_exencion_particular
    -- (factor_exencion es una columna calculada)

    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna');

    -- correccion de exencion DFL/2 para predios no habitacionales
    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
       set p.cod_exencion1 = null,
           p.factor_exencion1 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.cod_destino <> 'H';

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 1/8 finalizado');

    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
       set p.cod_exencion2 = null,
           p.factor_exencion2 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.cod_destino <> 'H';

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 2/8 finalizado');

    -- exencion por codigos de exencion
    update predio p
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
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 3/8 finalizado');

    -- exencion especial para DFL/2, exencion 1
    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
      join simulacion s
            on s.id = p_id_simulacion
      join eac 
            on eac.eac = s.eac
       set p.factor_exencion1 = (p.avaluo_terreno * 500 / p.superficie_agregada + p.avaluo_construccion)
                                * 50 
                                / p.avaluo_total 
                                / 100 -- valor es %
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.ano_exencion1 >= eac.ano
       and p.superficie_agregada > 500;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 4/8 finalizado');

    -- exencion factor especial para DFL/2, exencion 1
    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
      join simulacion s
            on s.id = p_id_simulacion
      join eac 
            on eac.eac = s.eac
      join dfl2 d
            on d.id_simulacion = p_id_simulacion
           and d.rol = p.rol 
       set p.factor_exencion1 = p.factor_exencion1 * d.fraccion_dfl2
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.ano_exencion1 >= eac.ano;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 5/8 finalizado');
    
    -- exencion especial para DFL/2, exencion 2
    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
      join simulacion s
            on s.id = p_id_simulacion
      join eac 
            on eac.eac = s.eac
       set p.factor_exencion2 = (p.avaluo_terreno * 500 / p.superficie_agregada + p.avaluo_construccion)
                                * 50 
                                / p.avaluo_total 
                                / 100 -- valor es %
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.ano_exencion2 >= eac.ano
       and p.superficie_agregada > 500;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 6/8 finalizado');

    -- exencion factor especial para DFL/2, exencion 1
    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
      join simulacion s
            on s.id = p_id_simulacion
      join eac 
            on eac.eac = s.eac
      join dfl2 d
            on d.id_simulacion = p_id_simulacion
           and d.rol = p.rol 
       set p.factor_exencion2 = p.factor_exencion2 * d.fraccion_dfl2
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.ano_exencion2 >= eac.ano;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_exencion.update 7/8 finalizado');
    
    -- exencion configurada
    update predio p
      join exencion_predio e 
            on e.id_simulacion = p_id_simulacion
           and e.rol = p.rol 
       set p.cod_exencion_ext = e.cod_exencion,
           p.factor_exencion_ext = e.factor_exencion
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna;

    insert into log(id_simulacion, texto) 
    values(p_id_simulacion, 'calcula_factor_exencion.update 8/8 finalizado');
    
    insert into log(id_simulacion, texto) 
    values(p_id_simulacion, concat('calcula_factor_exencion_comuna, comuna ', p_cod_comuna, ' procesada'));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna');
end;
//

delimiter ;

/*
prueba:
    call calcula_factor_exencion('14', 0);
*/
