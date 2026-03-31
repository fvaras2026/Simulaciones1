delimiter ;
drop procedure if exists avaluo30.cat_ins_predios_terreno;
drop procedure if exists avaluo30.cat_ins_predios_terreno_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_predios_terreno_pais(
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

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_ins_predios_terreno_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, '0', 'cat_ins_predios_terreno_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_ins_predios_terreno(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_ins_predios_terreno_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_predios_terreno(
    p_id_catastro int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_terreno, predios individuales') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_terreno, predios individuales');

    -- AH de las lineas de terreno propias,
    -- se toma linea propia con > superficie (si hay empate, la de menor num_linea)
    insert into av30_catastro_ext.predio_terreno(
           id_catastro,
           rol,
           rol_superficie_maxima,
           num_linea_superficie_maxima,
           superficie
    )
    select p.id_catastro,
           p.rol,
           p.rol,
           l.num_linea,
           l.superficie
      from av30_catastro.predio p
      left join av30_catastro_ext.predio_terreno p0
            on p0.id_catastro = p_id_catastro
           and p0.rol = p.rol
      join av30_catastro.linea l
            on l.id_catastro = p_id_catastro
           and l.rol = p.rol
           and l.tipo_terreno = 1
      left join av30_catastro.linea l0
            on l0.id_catastro = p_id_catastro
           and l0.rol = p.rol
           and l0.tipo = l.tipo
           and (l0.superficie > l.superficie or (l0.superficie = l.superficie and l0.num_linea < l.num_linea))
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna
       and p0.rol is null
       and l0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_terreno, predios individuales');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_linea_terreno, BC asociados');

    -- lineas de terreno de bienes comunes asociados
    insert into av30_catastro_ext.predio_linea_terreno(
           id_catastro,
           rol,
           rol_asociado,
           tipo_rol_asociado,
           num_linea,
           superficie
    )
    select p.id_catastro,
           p.rol,
           b.rol,
           b.tipo,
           l.num_linea,
           l.superficie
      from av30_catastro.predio p
      join av30_catastro.bien_comun bc 
            on bc.id_catastro = p_id_catastro
           and bc.rol_predio = p.rol 
      join av30_catastro.predio b 
            on b.id_catastro = p_id_catastro 
           and b.rol = bc.rol_bien_comun 
           and b.tipo = 'BC'
      join av30_catastro.linea l
            on l.id_catastro = p_id_catastro
           and l.rol = b.rol
           and l.tipo_terreno = 1
      left join av30_catastro_ext.predio_linea_terreno l0
            on l0.id_catastro = p_id_catastro
           and l0.rol = p.rol
           and l0.rol_asociado = b.rol
           and l0.num_linea = l.num_linea
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna
       and p.tiene_bien_comun = 1
       and l0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_linea_terreno, BC asociados');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_linea_terreno, hijos asociados');

    -- lineas de terreno de hijos asociados
    insert into av30_catastro_ext.predio_linea_terreno(
           id_catastro,
           rol,
           rol_asociado,
           tipo_rol_asociado,
           num_linea,
           superficie
    )
    select p.id_catastro,
           p.rol,
           h.rol,
           h.tipo,
           l.num_linea,
           l.superficie
      from av30_catastro.predio p
      join av30_catastro.predio h 
            on h.id_catastro = p_id_catastro 
           and h.rol_padre = p.rol
           and h.tipo = 'PA'
      join av30_catastro.linea l
            on l.id_catastro = p_id_catastro
           and l.rol = h.rol
           and l.tipo_terreno = 1
      left join av30_catastro_ext.predio_linea_terreno l0
            on l0.id_catastro = p_id_catastro
           and l0.rol = p.rol
           and l0.rol_asociado = h.rol
           and l0.num_linea = l.num_linea
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna
       and p.tipo = 'RP'
       and l0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_linea_terreno, hijos asociados');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_terreno, copropiedades y predios padre');

    -- lineas de terreno de predios asociados,
    -- se toma linea con > superficie (si hay empate, la de menor rol/num_linea)
    insert into av30_catastro_ext.predio_terreno(
           id_catastro,
           rol,
           rol_superficie_maxima,
           num_linea_superficie_maxima,
           superficie
    )
    select p.id_catastro,
           p.rol,
           l.rol_asociado,
           l.num_linea,
           l.superficie
      from av30_catastro.predio p
      left join av30_catastro_ext.predio_terreno p0
            on p0.id_catastro = p_id_catastro
           and p0.rol = p.rol
      join av30_catastro_ext.predio_linea_terreno l
            on l.id_catastro = p_id_catastro
           and l.rol = p.rol
      left join av30_catastro_ext.predio_linea_terreno l0
            on l0.id_catastro = p_id_catastro
           and l0.rol = p.rol
           and (l0.superficie > l.superficie or 
                (l0.superficie = l.superficie and l0.rol_asociado < l.rol_asociado) or
                (l0.superficie = l.superficie and l0.rol_asociado = l.rol_asociado and l0.num_linea < l.num_linea)
               )
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna
       and p0.rol is null
       and l0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_terreno, copropiedades y predios padre');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_terreno, predios sin terreno');

    insert into av30_catastro_ext.predio_terreno(
           id_catastro,
           rol,
           rol_superficie_maxima
    )
    select p.id_catastro,
           p.rol,
           p.rol
      from av30_catastro.predio p
      left join av30_catastro_ext.predio_terreno p0
            on p0.id_catastro = p_id_catastro
           and p0.rol = p.rol
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna
       and p0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_predios_terreno, insert into predio_terreno, predios sin terreno');
end;
//

delimiter ;
