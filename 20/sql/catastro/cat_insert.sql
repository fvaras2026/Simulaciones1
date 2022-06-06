use avaluo20;

delimiter ;
drop procedure if exists cat_insert;

delimiter //
create 
-- definer = jnavarro 
procedure cat_insert(
    p_simulacion int,         -- id catastro simulacion informatica
    inout p_id_simulacion int -- id simulacion catastro (interno)
)
modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    if p_id_simulacion is null then
        select max(id)
          into p_id_simulacion
          from simulacion
         where simulacion = p_simulacion
           and origen = 'C';
    end if;

    if p_id_simulacion is null then
        call insert_simulacion(
                p_simulacion,
                p_simulacion,
                'C', -- origen: catastro
                'P', -- tipo: poblamiento
                concat('catastro simulacion ', convert(p_simulacion, char)),
                p_id_simulacion);
        insert into log(id_simulacion, texto) values(p_id_simulacion, 'simulacion insertada');
        commit;
    end if;
    
    call inicia_reinicia_tarea(p_id_simulacion, '0', 'cat_insert');
    
    call insert_parametros(p_id_simulacion);
    commit;

    call cat_ins_predios(p_id_simulacion);
    commit;

    open l_cur_comuna;
    comuna_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        call cat_ins_bienes_comunes(p_id_simulacion, l_cod_comuna);
        call cat_ins_lineas(p_id_simulacion, l_cod_comuna);
        commit;
    end loop;

    close l_cur_comuna;

    call cat_corrige_superficie_lineas(p_id_simulacion);
    call completa_superficie_predios(p_id_simulacion);
    commit;

    set l_done := false;
    open l_cur_comuna;
    comuna_loop_2: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop_2;
        end if;

        call registra_factores_predios_comuna(p_id_simulacion, l_cod_comuna);
        call calcula_factor_exencion_comuna(p_id_simulacion, l_cod_comuna);
        call registra_ah_predios_comuna(p_id_simulacion, l_cod_comuna);
        call registra_bien_comun_predios_comuna(p_id_simulacion, l_cod_comuna);
        call registra_destino_predio_lineas_comuna(p_id_simulacion, l_cod_comuna);
        commit;
    end loop;
        
    close l_cur_comuna;

    -- insert into catastro
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'catastro insertado');
    call finaliza_tarea(p_id_simulacion, '0', 'cat_insert');
    commit;
end;
//

delimiter ;
