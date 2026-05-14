delimiter ;
drop procedure if exists avaluo30.cat_ins_lineas;
drop procedure if exists avaluo30.cat_ins_lineas_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_lineas_pais(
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

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_ins_lineas_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_ins_lineas_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_ins_lineas(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_ins_lineas_pais');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_lineas(
    p_id_catastro int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_ins_lineas') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_lineas');

    insert into av30_catastro.linea(
           id_catastro,
           rol,
           tipo,
           num_linea,
           ano_construccion,
           cod_ah,
           cod_destino_predio,
           cod_destino,
           cod_clase,
           calidad,
           sector,
           superficie,
           cod_exencion,           
           numero_piso,
           frente,
           fondo_ext,
           factor_frente_fondo,
           factor_superficie,
           cod_excepcion,
           factor_excepcion,
           factor_altura,
           factor_guia_terreno,
           factor_corrector_terreno,
           factor_depreciacion,
           factor_guia_comercial,
           factor_corrector_comercial,
           factor_otros,
           cod_condicion,
           avaluo)
    select p_id_catastro,
           l.rol,
           case when l.lp_tipo_linea = 'C' then 'CO' else 'TN' end as tipo,
           l.lp_numero,
           l.lp_agno_construccion,
           l.lp_zdcs_codigo,
           p.cod_destino,
           l.lp_dest_codigo,
           case when l.lp_tipo_linea = 'C' then l.lp_clco_codigo else l.lp_clss_codigo end as cod_clase,
           l.lp_caco,
           l.lp_seco_codigo,
           coalesce(case when l.lp_tipo_linea = 'C' then l.lp_superficie_volumen else l.lp_superficie end, 0),
           l.lp_tiex_codigo,
           l.lp_numero_pisos,
           l.lp_frente,
           l.lp_fondo,
           l.lp_aj_frefondo,
           l.lp_aj_superf,
           l.lp_aj_cexcep_cod,
           case when l.lp_aj_cexcep_fac = 0 then null else l.lp_aj_cexcep_fac end,
           l.lp_aj_altura,
           l.lp_coef_guia,
           l.lp_coef_corrector_terr,
           l.lp_coef_edad_construccion,
           l.lp_coef_guia_com,
           l.lp_coef_corrector_com,
           case when l.lp_tipo_linea = 'C' and l.lp_otro_coef = 0 then 1 else l.lp_otro_coef end,
           l.lp_coes_codigo,
           l.lp_avaluo_total
      from av30_stage.linea l
      join av30_catastro.predio p
            on p.id_catastro = p_id_catastro
           and p.rol = l.rol
      left join av30_stage.linea l0
            on l0.rol = l.rol
           and l0.cod_comuna = p_cod_comuna 
           and l0.lp_tipo_linea = l.lp_tipo_linea
           and l0.lp_numero = l.lp_numero
           -- TODO: revisar la siguiente linea, ver lo que ocurrio en BC!
           and (l0.peac_eacs_codigo > l.peac_eacs_codigo or 
                (l0.peac_eacs_codigo = l.peac_eacs_codigo and l0.fecha_registro > l.fecha_registro))
     where l.comuna = p_cod_comuna
       and l0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_lineas');
end;
//

delimiter ;
