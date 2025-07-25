use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_destino;
drop procedure if exists avaluo30.calcula_exencion_destino_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_destino_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_exencion_destino(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_destino(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    /*
    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_comuna,
           cod_destino,
           tasa,
           avaluo_exento)

    select s.id,
           p.rol,
           a.avaluo,
           t.cod_comuna,
           t.cod_destino,
           0 as tasa,
           case when t.avaluo1 is null then a.avaluo else least(a.avaluo, t.avaluo1) end
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
      join av30_param_giro.tasas t
            on t.id_proceso = s.id
           and (t.cod_destino = p.cod_destino
                -- alternativas adicionales en destino habitacional
                or (t.cod_destino = 'H' and p.otro like '%H%' and a.avaluo <= t.avaluo1) 
               )
           and t.cod_comuna = p.cod_comuna
           and t.avaluo1 > 0 -- se esta calculando exencion
           -- condicion adicional para destino habitacional: tipo no es bien comun ni parte
           and (t.cod_destino <> 'H' or p.tipo not in ('BC', 'PA'))
     where s.id = p_id_proceso;
    */

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios habitacionales') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios habitacionales');

    -- predios habitacionales
    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_destino,
           tasa,
           avaluo_exento)
    select s.id,
           p.rol,
           a.avaluo,
           case when pp.es_simulacion0 = 0 then t.cod_destino else te.cod_destino end, 
           0 as tasa,
           least(a.avaluo, coalesce(case when pp.es_simulacion0 = 0 
                                         then t.avaluo_hasta
                                         else te.avaluo_hasta
                                    end, 
                                    a.avaluo))
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
      left join av30_param_giro.tasas t
            on pp.es_simulacion0 = 0 
           and t.id_param = s.id_param_tasa
           and t.tasa = 0
           and t.cod_destino = 'H'
      left join av30_proceso.tasas_eac te
            on pp.es_simulacion0 = 1 
           and te.eac = p.eac_base
           and te.tasa = 0
           and te.cod_destino = 'H'
     where s.id = p_id_proceso
       and case when pp.es_simulacion0 = 0 then t.tasa else te.tasa end = 0
       -- predio con destino habitacional
       and (p.cod_destino = 'H' or (p.otro like '%H%' and a.avaluo <= t.avaluo_hasta)) 
       -- condicion adicional para destino habitacional: tipo no es bien comun ni parte
       and p.tipo not in ('BC', 'PA');
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios habitacionales');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios no habitacionales');

    -- predios no habitacionales
    insert into av30_simulacion.predio_exencion_destino(
           id_proceso,
           rol,
           avaluo,
           cod_destino,
           tasa,
           avaluo_exento)
    select s.id,
           p.rol,
           a.avaluo,
           case when pp.es_simulacion0 = 0 then t.cod_destino else te.cod_destino end, 
           0 as tasa,
           least(a.avaluo, coalesce(case when pp.es_simulacion0 = 0 
                                         then t.avaluo_hasta
                                         else te.avaluo_hasta
                                    end, 
                                    a.avaluo))
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           -- predio con destino no habitacional
           and p.cod_destino <> 'H'
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
      left join av30_param_giro.tasas t
            on pp.es_simulacion0 = 0 
           and t.id_param = s.id_param_tasa
           and t.tasa = 0
           and t.cod_destino = '*'
      left join av30_proceso.tasas_eac te
            on pp.es_simulacion0 = 1 
           and te.eac = p.eac_base
           and te.tasa = 0
           and te.cod_destino = '*'
      left join av30_simulacion.predio_exencion_destino e
            on e.id_proceso = s.id
           and e.rol = p.rol
     where s.id = p_id_proceso
       and case when pp.es_simulacion0 = 0 then t.tasa else te.tasa end = 0
       and e.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_destino, predios no habitacionales');
end;
//

delimiter ;
