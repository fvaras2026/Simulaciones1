use avaluo30;

-- TODO: revisar, esto tal vez no se esta usando...

delimiter ;
drop procedure if exists avaluo30.registra_sim_predios_ext;
drop procedure if exists avaluo30.registra_sim_predios_ext_pais;

delimiter //
create 
-- definer = jnavarro 
procedure registra_sim_predios_ext_pais(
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

    if tarea_cerrada(p_id_proceso, '0', 'registra_sim_predios_ext_pais') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'registra_sim_predios_ext_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call registra_sim_predios_ext(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'registra_sim_predios_ext_pais');
end;
//

create 
-- definer = jnavarro 
procedure registra_sim_predios_ext(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'registra_sim_predios_ext') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_sim_predios_ext');

    insert into av30_simulacion_ext.predio(
           id_proceso,
           rol,
           afecto_coef_comercial
           )

    select distinct
           l.id_proceso,
           l.rol,
           1
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_simulacion.linea_construccion l
            on l.id_proceso = p_id_proceso
           and l.rol = p.rol
           and (coalesce(l.factor_guia_comercial, 1) <> 1 or coalesce(l.factor_corrector_comercial, 1) <> 1)
     where s.id = p_id_proceso
       and p.cod_comuna = p_cod_comuna;
    
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_sim_predios_ext');
end;
//

delimiter ;
