use avaluo20;

delimiter ;
drop procedure if exists cat_ins_bienes_comunes;
drop procedure if exists cat_ins_bienes_comunes_pais;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_bienes_comunes_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_proceso, '0', 'cat_ins_bienes_comunes_pais') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'cat_ins_bienes_comunes_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_ins_bienes_comunes(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'cat_ins_bienes_comunes_pais');
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_bienes_comunes(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'cat_ins_bienes_comunes') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_bienes_comunes');

    insert into avaluo20.bien_comun(
           id_proceso,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
           )
    select p_id_proceso,
           p.rol,
           bc.rol_bc,
           bc.factor_prorrateo
      from avaluo20.predio p
      join avaluo20_stage.stg_bien_comun bc
            on bc.rol = p.rol
           and bc.eac = p.eac_base
      left join avaluo20_stage.stg_bien_comun bc0
            on bc0.rol = bc.rol
           and bc0.rol_bc = bc.rol_bc 
           and (bc0.eac > bc.eac or 
                (bc0.eac = bc.eac and bc0.fecha_carga_dw > bc.fecha_carga_dw))
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna
       and bc0.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_bienes_comunes');
end;
//

delimiter ;
