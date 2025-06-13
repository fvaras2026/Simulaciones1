delimiter ;
drop procedure if exists avaluo30.cat_ins_predios_exencion;
drop procedure if exists avaluo30.cat_ins_predios_exencion_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_predios_exencion_pais(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from av30_general.comuna_proceso
      order by 1;
    declare continue handler for not found set l_done = true;

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_ins_predios_exencion_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, '0', 'cat_ins_predios_exencion_pais');

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_exencion_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_ins_predios_exencion(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_ins_predios_exencion_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_predios_exencion(
    p_id_catastro int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 1');

    insert into av30_catastro.predio_exencion(
           id_catastro,
           rol,
           numero,
           cod_exencion,
           ano_exencion,
           factor_exencion
    )
    select p_id_catastro,
           p.rol,
           1,
           e.codigo,
           p.peac_agno_term_exencion1,
           e.factor
      from av30_stage.predio p
      left join av30_general.exencion e
            on e.codigo = lpad(p.peac_tiex_codigo1, 3, '0')
     where p.comuna = p_cod_comuna_cnp
       and p.peac_tiex_codigo1 <> '';

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 1');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 2');

    insert into av30_catastro.predio_exencion(
           id_catastro,
           rol,
           numero,
           cod_exencion,
           ano_exencion,
           factor_exencion
    )
    select p_id_catastro,
           p.rol,
           2,
           e.codigo,
           p.peac_agno_term_exencion2,
           e.factor
      from av30_stage.predio p
      left join av30_general.exencion e
            on e.codigo = lpad(p.peac_tiex_codigo2, 3, '0')
     where p.comuna = p_cod_comuna_cnp
       and p.peac_tiex_codigo2 <> '';

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 2');

    /* se elimina lo que sigue, es dependiente del EAC, no corresponde a catastro!
    call inicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion, update predio');

    update av30_proceso.proceso c
      join av30_proceso.eac eac
            on eac.eac = c.eac
      join av30_catastro.predio p
            on p.id_proceso = c.id
           and p.cod_comuna_cnp = p_cod_comuna_cnp
      join av30_catastro.predio_exencion e
            on e.id_proceso = p.id_proceso
           and e.rol = p.rol
      join av30_general.exencion ex
            on ex.codigo = e.cod_exencion
           and (e.ano_exencion is null or e.ano_exencion >= eac.ano) -- descarta exenciones vencidas
           and (ex.exencion_dfl2 = 0 or p.cod_destino = 'H')         -- descarta exenciones dfl2 para predios no habitacionales 
       set p.cod_exencion = e.cod_exencion,
           p.factor_exencion = e.factor_exencion,
           p.ano_exencion = e.ano_exencion   
     where p.id_proceso = p_id_proceso
       and p.cod_comuna_cnp = p_cod_comuna_cnp
       and not exists (
           select 1
             from av30_catastro.predio_exencion e0
             join av30_general.exencion ex0
                   on ex0.codigo = e0.cod_exencion
                  and (e0.ano_exencion is null or e0.ano_exencion >= eac.ano) -- descarta exenciones vencidas
                  and (ex0.exencion_dfl2 = 0 or p.cod_destino = 'H')          -- descarta exenciones dfl2 para predios no habitacionales 
            where e0.id_proceso = p.id_proceso
              and e0.rol = p.rol
              and (e0.factor_exencion > e.factor_exencion or
                   (e0.factor_exencion = e.factor_exencion and e0.cod_exencion < e.cod_exencion) or
                   (e0.factor_exencion = e.factor_exencion and e0.cod_exencion = e.cod_exencion and e0.ano_exencion > e.ano_exencion)
                  )
       );

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion, update predio');
    */

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion');
end;
//

delimiter ;
