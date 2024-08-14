-- TODO: revisar, esto tal vez no se esta usando...

delimiter ;
drop procedure if exists avaluo30.registra_sim_predios_ext;
drop procedure if exists avaluo30.registra_sim_predios_ext_pais;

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

        if not avaluo30.comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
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
           num_linea_min,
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
end;
//

delimiter ;
