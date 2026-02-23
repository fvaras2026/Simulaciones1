use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_exencion_factor_dfl2_500;
drop procedure if exists avaluo30.calcula_exencion_factor_dfl2_500_comuna;
drop procedure if exists avaluo30.calcula_exencion_factor_dfl2_500_pais;
drop procedure if exists avaluo30.calcula_exencion_factor_dfl2_500_todo;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.calcula_exencion_factor_dfl2_500_pais(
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

        call avaluo30.calcula_exencion_factor_dfl2_500_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_exencion_factor_dfl2_500_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor_dfl2_500') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor_dfl2_500');

    insert into av30_simulacion.predio_exencion_factor_dfl2_500 (
           id_proceso,
           rol,
           factor
    )
    select distinct -- por si algun predio tiene 2 exenciones DFL/2
           p_id_proceso,
           p.rol,
           -- (a.avaluo_construccion + a.avaluo_terreno * 500 / p.superficie_agregada) / a.avaluo 
           (coalesce(a.avaluo_construccion, 0) + coalesce(a.avaluo_terreno, 0) * 500 / p.superficie) / a.avaluo 
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso 
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna 
      join av30_catastro.predio_exencion pe
            on pe.id_catastro = s.id_catastro
           and pe.rol = p.rol
      -- join av30_general.exencion ex
      join av30_param_predio.exencion ex
            on ex.id_param = s.id_param_exencion
           and ex.tipo = 'P' 
           and ex.codigo = pe.cod_exencion
           -- TODO: analizar si tiene mas sentido considerar pp.ano_proceso en general...
           -- descarta exenciones vencidas
           and case when pp.es_simulacion0 = 0 then e.ano else pp.ano_proceso end <= coalesce(pe.ano_exencion, 3000)
           -- exenciones dfl2
           and ex.exencion_dfl2 = 1
      join av30_simulacion.predio_avaluo a 
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol 
     where s.id = p_id_proceso
       and p.superficie_agregada > 500
       and p.superficie > 0
       and a.avaluo > 0;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_exencion_factor_dfl2_500');   
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_exencion_factor_dfl2_500_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_simulacion.predio_exencion_factor_dfl2_500 (
           id_proceso,
           rol,
           factor
    )
    select distinct -- por si algun predio tiene 2 exenciones DFL/2
           p_id_proceso,
           p.rol,
           -- (a.avaluo_construccion + a.avaluo_terreno * 500 / p.superficie_agregada) / a.avaluo 
           (coalesce(a.avaluo_construccion, 0) + coalesce(a.avaluo_terreno, 0) * 500 / p.superficie) / a.avaluo 
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso 
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_catastro.predio_exencion pe
            on pe.id_catastro = s.id_catastro
           and pe.rol = p.rol
      -- join av30_general.exencion ex
      join av30_param_predio.exencion ex
            on ex.id_param = s.id_param_exencion
           and ex.tipo = 'P' 
           and ex.codigo = pe.cod_exencion
           -- TODO: analizar si tiene mas sentido considerar pp.ano_proceso en general...
           -- descarta exenciones vencidas
           and case when pp.es_simulacion0 = 0 then e.ano else pp.ano_proceso end <= coalesce(pe.ano_exencion, 3000)
           -- exenciones dfl2
           and ex.exencion_dfl2 = 1
      join av30_simulacion.predio_avaluo a 
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol 
     where s.id = p_id_proceso
       and p.superficie_agregada > 500
       and p.superficie > 0
       and a.avaluo > 0;
end;
//

delimiter ;
