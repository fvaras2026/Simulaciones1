use avaluo20;

delimiter ;
drop procedure if exists registra_factor_exencion;

delimiter //
create 
-- definer = jnavarro 
procedure registra_factor_exencion(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calculo de factores de exencion: factor_exencion1, factor_exencion2, factor_exencion_particular
    -- (factor_exencion es una columna calculada)

    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion');

    -- correccion de exencion DFL/2 para predios no habitacionales

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion, update predio.[cod_exencion1,factor_exencion1] (cod destino != ''H'')');

    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion1
           and e.exencion_dfl2 = 1
       set p.cod_exencion1 = null,
           p.factor_exencion1 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.cod_destino <> 'H';

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion, update predio.[cod_exencion1,factor_exencion1] (cod destino != ''H'')');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion, update predio.[cod_exencion2,factor_exencion2] (cod destino != ''H'')');

    update predio p
      join exencion e
            on e.cod_exencion = p.cod_exencion2
           and e.exencion_dfl2 = 1
       set p.cod_exencion2 = null,
           p.factor_exencion2 = 0
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.cod_destino <> 'H';

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion, update predio.[cod_exencion2,factor_exencion2] (cod destino != ''H'')');

    -- exencion por codigos de exencion

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion, update predio.[factor_exencion1,factor_exencion2]');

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

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion, update predio.[factor_exencion1,factor_exencion2]');
    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'registra_factor_exencion');
end;
//

delimiter ;
