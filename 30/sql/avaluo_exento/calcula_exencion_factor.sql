use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_factor;
drop procedure if exists avaluo30.calcula_exencion_factor_comuna;
drop procedure if exists avaluo30.calcula_exencion_factor_pais;
drop procedure if exists avaluo30.calcula_exencion_factor_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_exencion_factor_pais(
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

        call calcula_exencion_factor_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_factor_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor');

    insert into av30_simulacion.predio_exencion_factores(
           id_proceso,
           rol,
           cod_exencion,
           ano_exencion,
           factor_exencion,
           fraccion_dfl2,
           factor_dfl2_500,
           avaluo_exento)
    select distinct
           s.id,
           p0.rol,
           pe.cod_exencion,
           pe.ano_exencion,
           ex.factor,
           dfl2.fraccion_dfl2, -- fraccion DFL/2 configurado en archivo param
           d500.factor,        -- factor debido a que superficie predio > 500
           ex.factor 
           * coalesce(dfl2.fraccion_dfl2, 1)
           * coalesce(d500.factor, 1)
           * a.avaluo
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso 
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p0
            on p0.id_catastro = s.id_catastro
           and p0.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p0.rol
      join av30_catastro.predio_exencion pe
            on pe.id_catastro = s.id_catastro
           and pe.rol = p0.rol
      -- join av30_general.exencion ex
      join av30_param_predio.exencion ex
            on ex.id_param = s.id_param_exencion
           and ex.tipo = 'P' 
           and ex.codigo = pe.cod_exencion
           -- TODO: analizar si tiene mas sentido considerar pp.ano_proceso en general...
           -- descarta exenciones vencidas
           and case when pp.es_simulacion0 = 0 then e.ano else pp.ano_proceso end <= coalesce(pe.ano_exencion, 3000)
           -- descarta exenciones dfl2 para predios no habitacionales 
           and (ex.exencion_dfl2 = 0 or p0.cod_destino = 'H')
      left join av30_param_predio.dfl2 dfl2 
            on dfl2.id_param = s.id_param_dfl2 
           and dfl2.rol = p0.rol
           and ex.exencion_dfl2 = 1
      left join av30_simulacion.predio_exencion_factor_dfl2_500 d500
            on d500.id_proceso = s.id_avaluo
           and d500.rol = p0.rol
           and ex.exencion_dfl2 = 1
     where s.id = p_id_proceso;

    insert into av30_simulacion.predio_exencion_factor(
           id_proceso,
           rol,
           avaluo,
           cod_exencion,
           ano_exencion,
           factor_exencion,
           fraccion_dfl2,
           factor_dfl2_500,
           avaluo_exento)

    select s.id,
           p.rol,
           p.avaluo,
           pf.cod_exencion,
           pf.ano_exencion,
           pf.factor_exencion,
           pf.fraccion_dfl2,
           pf.factor_dfl2_500,
           pf.avaluo_exento
      from av30_proceso.proceso s
      join av30_catastro.predio p0
            on p0.id_catastro = s.id_catastro
           and p0.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo p
            on p.id_proceso = s.id
           and p.rol = p0.rol 
      join av30_simulacion.predio_exencion_factores pf
            on pf.id_proceso = s.id
           and pf.rol = p0.rol
      left join av30_simulacion.predio_exencion_factores pf0 -- pf0 mejor que pf
            on pf0.id_proceso = s.id
           and pf0.rol = p0.rol
           and (pf0.avaluo_exento > pf.avaluo_exento or
                (pf0.avaluo_exento = pf.avaluo_exento and coalesce(pf0.ano_exencion, 10000) > coalesce(pf.ano_exencion, 10000)) or
                (pf0.avaluo_exento = pf.avaluo_exento and coalesce(pf0.ano_exencion, 10000) = coalesce(pf.ano_exencion, 10000) and pf0.cod_exencion < pf.cod_exencion)
               ) 
     where s.id = p_id_proceso
       and pf0.id_proceso is null; -- no hay pf0 mejor que pf => pf es el mejor (max factor)

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor');   
end;
//

create 
-- definer = jnavarro 
procedure calcula_exencion_factor_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_simulacion.predio_exencion_factores(
           id_proceso,
           rol,
           cod_exencion,
           ano_exencion,
           factor_exencion,
           fraccion_dfl2,
           factor_dfl2_500,
           avaluo_exento)
    select distinct
           s.id,
           p0.rol,
           pe.cod_exencion,
           pe.ano_exencion,
           ex.factor,
           dfl2.fraccion_dfl2, -- fraccion DFL/2 configurado en archivo param
           d500.factor,        -- factor debido a que superficie predio > 500
           ex.factor 
           * coalesce(dfl2.fraccion_dfl2, 1)
           * coalesce(d500.factor, 1)
           * a.avaluo
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso 
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p0
            on p0.id_catastro = s.id_catastro
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p0.rol
      join av30_catastro.predio_exencion pe
            on pe.id_catastro = s.id_catastro
           and pe.rol = p0.rol
      -- join av30_general.exencion ex
      join av30_param_predio.exencion ex
            on ex.id_param = s.id_param_exencion
           and ex.tipo = 'P' 
           and ex.codigo = pe.cod_exencion
           -- TODO: analizar si tiene mas sentido considerar pp.ano_proceso en general...
           -- descarta exenciones vencidas
           and case when pp.es_simulacion0 = 0 then e.ano else pp.ano_proceso end <= coalesce(pe.ano_exencion, 3000)
           -- descarta exenciones dfl2 para predios no habitacionales 
           and (ex.exencion_dfl2 = 0 or p0.cod_destino = 'H')
      left join av30_param_predio.dfl2 dfl2 
            on dfl2.id_param = s.id_param_dfl2 
           and dfl2.rol = p0.rol
           and ex.exencion_dfl2 = 1
      left join av30_simulacion.predio_exencion_factor_dfl2_500 d500
            on d500.id_proceso = s.id_avaluo
           and d500.rol = p0.rol
           and ex.exencion_dfl2 = 1
     where s.id = p_id_proceso;

    insert into av30_simulacion.predio_exencion_factor(
           id_proceso,
           rol,
           avaluo,
           cod_exencion,
           ano_exencion,
           factor_exencion,
           fraccion_dfl2,
           factor_dfl2_500,
           avaluo_exento)

    select s.id,
           p.rol,
           p.avaluo,
           pf.cod_exencion,
           pf.ano_exencion,
           pf.factor_exencion,
           pf.fraccion_dfl2,
           pf.factor_dfl2_500,
           pf.avaluo_exento
      from av30_proceso.proceso s
      join av30_catastro.predio p0
            on p0.id_catastro = s.id_catastro
      join av30_simulacion.predio_avaluo p
            on p.id_proceso = s.id
           and p.rol = p0.rol 
      join av30_simulacion.predio_exencion_factores pf
            on pf.id_proceso = s.id
           and pf.rol = p0.rol
      left join av30_simulacion.predio_exencion_factores pf0 -- pf0 mejor que pf
            on pf0.id_proceso = s.id
           and pf0.rol = p0.rol
           and (pf0.avaluo_exento > pf.avaluo_exento or
                (pf0.avaluo_exento = pf.avaluo_exento and coalesce(pf0.ano_exencion, 10000) > coalesce(pf.ano_exencion, 10000)) or
                (pf0.avaluo_exento = pf.avaluo_exento and coalesce(pf0.ano_exencion, 10000) = coalesce(pf.ano_exencion, 10000) and pf0.cod_exencion < pf.cod_exencion)
               ) 
     where s.id = p_id_proceso
       and pf0.id_proceso is null; -- no hay pf0 mejor que pf => pf es el mejor (max factor)
end;
//

delimiter ;
