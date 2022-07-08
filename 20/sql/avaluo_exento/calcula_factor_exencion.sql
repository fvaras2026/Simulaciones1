use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_exencion;
drop procedure if exists calcula_factor_exencion_comuna;
drop procedure if exists registra_factor_exencion_comuna;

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

        call registra_factor_exencion_comuna(p_id_simulacion, l_cod_comuna);
        call calcula_factor_exencion_comuna(p_id_simulacion, l_cod_comuna);

        commit;

    end loop;
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_factor_exencion_comuna(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calculo de factores de exencion: factor_exencion1, factor_exencion2, factor_exencion_particular
    -- (factor_exencion es una columna calculada)

    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna');

    -- correccion de exencion DFL/2 para predios no habitacionales

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna, update predio.[cod_exencion1,factor_exencion1] (cod destino != ''H'')');

    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
       set p.cod_exencion1 = null,
           p.factor_exencion1 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.cod_destino <> 'H';

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna, update predio.[cod_exencion1,factor_exencion1] (cod destino != ''H'')');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna, update predio.[cod_exencion2,factor_exencion2] (cod destino != ''H'')');

    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
       set p.cod_exencion2 = null,
           p.factor_exencion2 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.cod_destino <> 'H';

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna, update predio.[cod_exencion2,factor_exencion2] (cod destino != ''H'')');

    -- exencion por codigos de exencion

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna, update predio.[factor_exencion1,factor_exencion2]');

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

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna, update predio.[factor_exencion1,factor_exencion2]');
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion_comuna');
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

    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna');

    -- exencion especial para DFL/2, exencion 1

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion1 (DFL/2, sup > 500)');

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

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion1 (DFL/2, sup > 500)');

    -- exencion factor especial para DFL/2, exencion 1

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion1 (DFL/2)');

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

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion1 (DFL/2)');

    -- exencion especial para DFL/2, exencion 2

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion2 (DFL/2, sup > 500)');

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
    
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion2 (DFL/2, sup > 500)');

    -- exencion factor especial para DFL/2, exencion 2

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion2 (DFL/2)');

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

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.factor_exencion2 (DFL/2)');

    -- exencion configurada

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.[cod_exencion_ext,factor_exencion_ext]');

    update predio p
      join exencion_predio e 
            on e.id_simulacion = p_id_simulacion
           and e.rol = p.rol 
       set p.cod_exencion_ext = e.cod_exencion,
           p.factor_exencion_ext = e.factor_exencion
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna;

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna, update predio.[cod_exencion_ext,factor_exencion_ext]');
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_exencion_comuna');
end;
//

delimiter ;

/*
prueba:
    call calcula_factor_exencion('14', 0);
*/
