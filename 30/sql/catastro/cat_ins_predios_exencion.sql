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
    declare l_id_param_exencion int;

    select pc.id
      into l_id_param_exencion
      from av30_catastro.catastro c
      join av30_proceso.param_compuesto pc
            on pc.eac = c.eac
           and pc.nombre = 'exencion'
           and pc.activo = 1
     where c.id = p_id_catastro;

    if l_id_param_exencion is null then
        signal sqlstate '45001' 
           set message_text = 'no se ha definido param_compuesto ''exencion'' para EAC';
    end if;
    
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
      -- left join av30_general.exencion e
      join av30_param_predio.exencion e
            on e.id_param = l_id_param_exencion
           and e.tipo = 'P'
           and e.codigo = lpad(p.peac_tiex_codigo1, 3, '0')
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
      -- left join av30_general.exencion e
      join av30_param_predio.exencion e
            on e.id_param = l_id_param_exencion
           and e.tipo = 'P'
           and e.codigo = lpad(p.peac_tiex_codigo2, 3, '0')
     where p.comuna = p_cod_comuna_cnp
       and p.peac_tiex_codigo2 <> '';

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion, insert exencion 2');

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios_exencion');
end;
//

delimiter ;
