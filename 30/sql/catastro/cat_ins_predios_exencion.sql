use avaluo30;

delimiter ;
drop procedure if exists cat_ins_predios_exencion;
drop procedure if exists cat_ins_predios_exencion_pais;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_predios_exencion_pais(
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
      order by codigo;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_proceso, '0', 'cat_ins_predios_exencion_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'cat_ins_predios_exencion_pais');

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_exencion_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_ins_predios_exencion(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'cat_ins_predios_exencion_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_predios_exencion(
    p_id_proceso int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion');

    call inicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 1');

    insert into av30_catastro.predio_exencion(
           id_proceso,
           rol,
           cod_exencion,
           ano_exencion,
           factor_exencion
    )
    select p_id_proceso,
           p.rol,
           p.peac_tiex_codigo1,
           p.peac_agno_term_exencion1,
           e.factor
      from av30_stage.predio p
      left join av30_general.exencion e
            on e.codigo = p.peac_tiex_codigo1
     where p.comuna = p_cod_comuna_cnp
       and p.peac_tiex_codigo1 <> '';

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 1');

    call inicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 2');

    insert into av30_catastro.predio_exencion(
           id_proceso,
           rol,
           cod_exencion,
           ano_exencion,
           factor_exencion
    )
    select p_id_proceso,
           p.rol,
           p.peac_tiex_codigo2,
           p.peac_agno_term_exencion2,
           e.factor
      from av30_stage.predio p
      left join av30_general.exencion e
            on e.codigo = p.peac_tiex_codigo2
     where p.comuna = p_cod_comuna_cnp
       and p.peac_tiex_codigo2 <> '';

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 2');

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_exencion');
end;
//

delimiter ;
