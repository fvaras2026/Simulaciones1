-- TODO: revisar, esto tal vez no se esta usando...

delimiter ;
drop procedure if exists avaluo30.registra_sim_predios_ext;
drop procedure if exists avaluo30.registra_sim_predios_ext_pais;
drop procedure if exists avaluo30.registra_sim_predios_ext_todo;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.registra_sim_predios_ext_pais(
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

    if avaluo30.tarea_cerrada(p_id_proceso, '0', 'registra_sim_predios_ext_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, '0', 'registra_sim_predios_ext_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.registra_sim_predios_ext(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_proceso, '0', 'registra_sim_predios_ext_pais');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.registra_sim_predios_ext(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'registra_sim_predios_ext') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_sim_predios_ext');

    /*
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
    */

    -- TODO: para aquellos predios que queden sin AH,
    --       buscar AH en otra linea, o en hijos, o en bienes comunes
    insert into av30_simulacion_ext.predio_terreno(
           id_proceso,
           rol,
           num_linea,
           cod_ah, -- ah de linea de terreno, de parte, o de bien comun
           cod_excepcion,
           factor_ah,
           factor_altura,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_rebaja_camino,
           factor_superficie,
           valor_unitario
           )
    select s.id_avaluo,
           p.rol,
           l.num_linea,
           l.cod_ah,
           l.cod_excepcion,
           lt.factor_ah,
           lt.factor_altura,
           lt.factor_corrector_terreno,
           lt.factor_excepcion,
           lt.factor_frente_fondo,
           lt.factor_guia_terreno,
           lt.factor_rebaja_camino,
           lt.factor_superficie,
           lt.valor_unitario
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      left join (
    select p.rol, min(l.num_linea) num_linea
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.linea_terreno l
            on l.id_proceso = s.id_avaluo
           and l.rol = p.rol
     where s.id_avaluo = p_id_proceso
     group by p.rol) h
            on h.rol = p.rol
      left join av30_simulacion.linea l
            on l.id_proceso = s.id_avaluo
           and l.rol = p.rol
           and l.tipo_terreno = 1
           and l.num_linea = h.num_linea
      left join av30_simulacion.linea_terreno lt
            on lt.id_proceso = s.id_avaluo
           and lt.rol = p.rol
           and lt.num_linea = h.num_linea
     where s.id_avaluo = p_id_proceso;

    call avaluo30.cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_sim_predios_ext');

    -- TODO: completar con codigo de avaluo30.registra_sim_predios_ext_todo
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.registra_sim_predios_ext_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- AH de las lineas de terreno propias,
    -- se toma linea propia con > superficie (si hay empate, la de menor num_linea)
    insert into av30_simulacion_ext.predio_terreno(
           id_proceso,
           rol,
           num_linea,
           cod_ah, -- ah de linea de terreno, de parte, o de bien comun
           cod_excepcion,
           factor_ah,
           factor_altura,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_rebaja_camino,
           factor_superficie,
           valor_unitario
           )
    select s.id_avaluo,
           p.rol,
           ls.num_linea,
           ls.cod_ah,
           ls.cod_excepcion,
           lt.factor_ah,
           lt.factor_altura,
           lt.factor_corrector_terreno,
           lt.factor_excepcion,
           lt.factor_frente_fondo,
           lt.factor_guia_terreno,
           lt.factor_rebaja_camino,
           lt.factor_superficie,
           lt.valor_unitario
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      left join av30_simulacion_ext.predio_terreno p0
            on p0.id_proceso = s.id_avaluo 
           and p0.rol = p.rol
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
           and l.tipo_terreno = 1
      join av30_simulacion.linea ls
            on ls.id_proceso = s.id_avaluo
           and ls.rol = p.rol
           and ls.tipo = l.tipo
           and ls.num_linea = l.num_linea
      join av30_simulacion.linea_terreno lt
            on lt.id_proceso = s.id_avaluo
           and lt.rol = p.rol
           and lt.num_linea = l.num_linea
      left join av30_catastro.linea l0
            on l0.id_catastro = s.id_catastro
           and l0.rol = p.rol
           and l0.tipo = l.tipo
           and (l0.superficie > l.superficie or (l0.superficie = l.superficie and l0.num_linea < l.num_linea))
     where s.id_avaluo = p_id_proceso
       and p0.rol is null
       and l0.rol is null;

    -- lineas de terreno de bienes comunes asociados
    insert into av30_simulacion_ext.predio_linea_terreno(
           id_proceso,
           rol,
           rol_asociado,
           num_linea,
           superficie
    )
    select s.id_avaluo,
           p.rol,
           b.rol,
           l.num_linea,
           l.superficie
      from av30_proceso.proceso s
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id_avaluo
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = ps.rol
           and p.tiene_bien_comun = 1
      join av30_catastro.bien_comun bc 
            on bc.id_catastro = s.id_catastro
           and bc.rol_predio = p.rol 
      join av30_catastro.predio b 
            on b.id_catastro = s.id_catastro 
           and b.rol = bc.rol_bien_comun 
           and b.tipo = 'BC'
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = b.rol
           and l.tipo_terreno = 1
      left join av30_simulacion_ext.predio_linea_terreno p0
            on p0.id_proceso = s.id_avaluo 
           and p0.rol = p.rol
           and p0.rol_asociado = b.rol
           and p0.num_linea = l.num_linea
     where s.id_avaluo = p_id_proceso
       and p0.rol is null;

    -- lineas de terreno de hijos asociados
    insert into av30_simulacion_ext.predio_linea_terreno(
           id_proceso,
           rol,
           rol_asociado,
           num_linea,
           superficie
    )
    select s.id_avaluo,
           p.rol,
           h.rol,
           l.num_linea,
           l.superficie
      from av30_proceso.proceso s
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id_avaluo
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = ps.rol
           and p.tipo = 'RP'
      join av30_catastro.predio h 
            on h.id_catastro = s.id_catastro 
           and h.rol_padre = p.rol
           and h.tipo = 'PA'
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = h.rol
           and l.tipo_terreno = 1
      left join av30_simulacion_ext.predio_linea_terreno p0
            on p0.id_proceso = s.id_avaluo 
           and p0.rol = p.rol
           and p0.rol_asociado = h.rol
           and p0.num_linea = l.num_linea
     where s.id_avaluo = p_id_proceso
       and p0.rol is null;

    -- lineas de terreno de predios asociados,
    -- se toma linea con > superficie (si hay empate, la de menor rol/num_linea)
    insert into av30_simulacion_ext.predio_terreno(
           id_proceso,
           rol,
           num_linea,
           cod_ah, -- ah de linea de terreno, de parte, o de bien comun
           cod_excepcion,
           factor_ah,
           factor_altura,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_rebaja_camino,
           factor_superficie,
           valor_unitario
           )
    select s.id_avaluo,
           p.rol,
           ls.num_linea,
           ls.cod_ah,
           ls.cod_excepcion,
           lt.factor_ah,
           lt.factor_altura,
           lt.factor_corrector_terreno,
           lt.factor_excepcion,
           lt.factor_frente_fondo,
           lt.factor_guia_terreno,
           lt.factor_rebaja_camino,
           lt.factor_superficie,
           lt.valor_unitario
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      left join av30_simulacion_ext.predio_terreno p0
            on p0.id_proceso = s.id_avaluo 
           and p0.rol = p.rol
      join av30_simulacion_ext.predio_linea_terreno l
            on l.id_proceso = s.id_avaluo
           and l.rol = p.rol
      left join av30_simulacion_ext.predio_linea_terreno l0
            on l0.id_proceso = s.id_avaluo
           and l0.rol = p.rol
           and (l0.superficie > l.superficie or 
                (l0.superficie = l.superficie and l0.rol_asociado < l.rol_asociado) or
                (l0.superficie = l.superficie and l0.rol_asociado = l.rol_asociado and l0.num_linea < l.num_linea)
               )
      join av30_simulacion.linea ls
            on ls.id_proceso = s.id_avaluo
           and ls.rol = l.rol_asociado
           and ls.tipo_terreno = 1
           and ls.num_linea = l.num_linea
      join av30_simulacion.linea_terreno lt
            on lt.id_proceso = s.id_avaluo
           and lt.rol = l.rol_asociado
           and lt.num_linea = l.num_linea
     where s.id_avaluo = p_id_proceso
       and p0.rol is null
       and l0.rol is null;
end;
//

delimiter ;
