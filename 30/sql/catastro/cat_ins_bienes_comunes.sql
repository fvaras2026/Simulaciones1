delimiter ;
drop procedure if exists avaluo30.cat_ins_bienes_comunes;
drop procedure if exists avaluo30.cat_ins_bienes_comunes_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_bienes_comunes_pais(
    p_id_catastro int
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

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_ins_bienes_comunes_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_ins_bienes_comunes_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_ins_bienes_comunes(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_ins_bienes_comunes_pais');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_bienes_comunes(
    p_id_catastro int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_ins_bienes_comunes') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_bienes_comunes');

    insert into av30_catastro.bien_comun(
           id_catastro,
           rol_predio,
           rol_bien_comun,
           num_bien_comun,
           factor_prorrateo
           )
    select distinct
           p.id_catastro,
           p.rol,
           bc.rol_bc,
           cast(bc.pos as unsigned),
           bc.factor_prorrateo
      from av30_catastro.predio p
      join av30_stage.bien_comun bc
            on bc.rol = p.rol
           and bc.eac = p.eac_base
      left join av30_stage.bien_comun bc0
            on bc0.rol = bc.rol
           and bc0.rol_bc = bc.rol_bc 
           -- 17/10/2025: se elimina la condicion siguiente, los BC se cargan asociados al EAC que corresponde,
           --             por lo que no tiene sentido considerar EAC superiores en la condicion
           and (-- bc0.eac > bc.eac or 
                (bc0.eac = bc.eac and bc0.fecha_carga_dw > bc.fecha_carga_dw))
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna
       and bc0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_bienes_comunes');
end;
//

delimiter ;
