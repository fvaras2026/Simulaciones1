delimiter ;
drop procedure if exists avaluo30.cat_ins_predios;
drop procedure if exists avaluo30.cat_ins_predios_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_predios_pais(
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
      -- where codigo = '01101'
      order by 1;
    declare continue handler for not found set l_done = true;

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_ins_predios_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, '0', 'cat_ins_predios_pais');

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_ins_predios(p_id_catastro, l_cod_comuna);
        call avaluo30.cat_ins_predios_exencion(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_ins_predios_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_predios(
    p_id_catastro int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios');

    -- insert de predios, omitiendo hijos (que se insertan posteriormente)
    
    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios, insert 1');

    insert into av30_catastro.predio(
           id_catastro,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           -- rol_padre,
           eac_base,
           tipo,
           direccion,
           propietario,
           rut_propietario,
           direccion_postal,
           cod_comuna_postal,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_redondeo,
           avaluo,
           avaluo_exento_dw,
           moneda_avaluo_exento_dw,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo
           )
    select p_id_catastro,
           p.rol,
           coalesce(rcc.cod_comuna_actual, p.comuna),
           coalesce(rcc.manzana_actual, p.manzana),
           coalesce(rcc.num_predio_actual, p.predio),
           -- case when p.de_rol_cnp_padre != '000000000000000' then p.de_rol_cnp_padre else null end,
           p.peac_eacs_codigo,
           
           case when p.peac_ind_copropiedad = 'B' then 'BC' -- revisar!
                when p.peac_ind_padre_hijo  = 'P' then 'RP' -- revisar!
                when p.peac_ind_padre_hijo  = 'H' then 'PA' -- revisar!
                else 'RI' 
           end,
           pe.pnb_direccion_predial,
           pe.pnb_prop_nombre,
           concat(pe.pnb_prop_rut, '-', pe.pnb_prop_dv_rut),
           pe.pnb_direccion_postal,
           pe.pnb_comu_codigo_postal,
           p.peac_tica_codigo,
           p.peac_distancia_a_camino,
           case when p.peac_ind_copropiedad = 'C' then 1    -- revisar!
                else null 
           end,
           p.peac_dest_codigo,
           p.peac_ubicacion,
           p.peac_superficie_lin_tierra,
           nullif(p.peac_peri_agno_vig_desde, 0),
           nullif(p.peac_peri_agno_vig_hasta, 0),
           p.peac_piso_maximo,
           /*
           nullif(lpad(p.de_cod_exen_1, 3, '0'), '000') de_cod_exen_1,
           nullif(p.de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
           nullif(lpad(p.de_cod_exen_2, 3, '0'), '000') de_cod_exen_2,
           nullif(p.de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
           */
           p.peac_ind_otro_1,
           coalesce(p.peac_avaluo_lin_tierra, 0),
           coalesce(p.peac_avaluo_lin_constr, 0),
           coalesce(p.peac_avaluo_global, 0),
           coalesce(p.peac_avaluo_agroindustrial, 0),
           coalesce(p.peac_avaluo_casa_patronal, 0),
           coalesce(p.peac_avaluo_oocc, 0),
           coalesce(p.peac_avaluo_redondeo, 0),
           coalesce(p.peac_avaluo_total, 0),
           coalesce(p.peac_avaluo_exento, 0),
           p.peac_agno_calculo_exencion * 10 + p.peac_sem_calculo_exencion,
           p.peac_tian_codigo,
           p.peac_causal_apli_stasa,
           p.peac_cas_ini_ano * 10 + p.peac_cas_ini_sem,
           p.peac_cas_ter_ano * 10 + p.peac_cas_ter_sem
      from av30_stage.predio p
      join av30_stage.predio_ext pe
            on pe.rol = p.rol
      /* join av30_catastro.catastro ca
            on ca.id = p_id_catastro
      join av30_proceso.eac e
            on e.eac = ca.eac */
      /* join av30_proceso.eac_base e
            on e.id_catastro = p_id_catastro
           and e.eac_base = p.de_cod_eac
           and e.eac = pr.eac */
      left join av30_stage.predio p0
            on p0.rol = p.rol
           and (p0.peac_eacs_codigo > p.peac_eacs_codigo or 
                (p0.peac_eacs_codigo = p.peac_eacs_codigo and p0.fecha_registro > p.fecha_registro))
      left join av30_general.rol_cambio_comuna rcc
            on rcc.cod_comuna_cnp = p.comuna
           and rcc.manzana_cnp = p.manzana
           and rcc.num_predio_cnp = p.predio
      -- por ahora, cargo el catastro que se me entrega,
      -- el filtro por SNE se realiza al generar los predios de la simulacion
      -- left join av30_param_predio.sne sne
            -- on sne.id_catastro = pr.id
            -- on sne.id_param = pr.id_param_sne
           -- and sne.rol = coalesce(rcc.rol_actual, p.rol)
     where p.comuna = p_cod_comuna_cnp
       -- and (pr.procesa_solo_sne = 0 or p.rol = sne.rol)
       -- and (e.procesa_solo_sne = 0 or p.rol = sne.rol)
       and p.rol_padre is null
       and p0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios, insert 1');

    -- insert de predios hijos

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios, insert 2');

    insert into av30_catastro.predio(
           id_catastro,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           rol_padre,
           eac_base,
           tipo,
           direccion,
           propietario,
           rut_propietario,
           direccion_postal,
           cod_comuna_postal,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_redondeo,
           avaluo,
           -- probablemente el avaluo exento no tenga sentido para los hijos,
           -- pero por ahora lo cargamos igual
           avaluo_exento_dw,
           moneda_avaluo_exento_dw,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo
           )
    select p_id_catastro,
           p.rol,
           coalesce(rcc.cod_comuna_actual, p.comuna),
           coalesce(rcc.manzana_actual, p.manzana),
           coalesce(rcc.num_predio_actual, p.predio),
           p.rol_padre,
           p.peac_eacs_codigo,
           'PA', -- tipo
           pe.pnb_direccion_predial,
           pe.pnb_prop_nombre,
           concat(pe.pnb_prop_rut, '-', pe.pnb_prop_dv_rut),
           pe.pnb_direccion_postal,
           pe.pnb_comu_codigo_postal,
           p.peac_tica_codigo,
           p.peac_distancia_a_camino,
           case when p.peac_ind_copropiedad = 'S' then 1           -- revisar!
                else null 
           end,
           p.peac_dest_codigo,
           p.peac_ubicacion,
           p.peac_superficie_lin_tierra,
           nullif(p.peac_peri_agno_vig_desde, 0),
           nullif(p.peac_peri_agno_vig_hasta, 0),
           p.peac_piso_maximo,
           /*
           nullif(lpad(p.de_cod_exen_1, 3, '0'), '000') de_cod_exen_1,
           nullif(p.de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
           nullif(lpad(p.de_cod_exen_2, 3, '0'), '000') de_cod_exen_2,
           nullif(p.de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
           */
           p.peac_ind_otro_1,
           coalesce(p.peac_avaluo_lin_tierra, 0),
           coalesce(p.peac_avaluo_lin_constr, 0),
           coalesce(p.peac_avaluo_global, 0),
           coalesce(p.peac_avaluo_agroindustrial, 0),
           coalesce(p.peac_avaluo_casa_patronal, 0),
           coalesce(p.peac_avaluo_oocc, 0),
           coalesce(p.peac_avaluo_redondeo, 0),
           coalesce(p.peac_avaluo_total, 0),
           coalesce(p.peac_avaluo_exento, 0),
           p.peac_agno_calculo_exencion * 10 + p.peac_sem_calculo_exencion,
           p.peac_tian_codigo,
           p.peac_causal_apli_stasa,
           p.peac_cas_ini_ano * 10 + p.peac_cas_ini_sem,
           p.peac_cas_ter_ano * 10 + p.peac_cas_ter_sem
      from av30_stage.predio p
      join av30_stage.predio_ext pe
            on pe.rol = p.rol
      /* join av30_proceso.proceso pr
            on pr.id = p_id_catastro */
      /* join av30_proceso.eac_base e
            on e.id_catastro = p_id_catastro
           and e.eac_base = p.de_cod_eac
           and e.eac = pr.eac */
      /* join av30_proceso.eac e
            on e.eac = pr.eac */
      /* left join av30_param_predio.sne sne
            -- on sne.id_catastro = pr.id
            on sne.id_param = pr.id_param_sne
           and sne.rol = p.rol_padre */
      left join av30_stage.predio p0
            on p0.rol = p.rol
           and (p0.peac_eacs_codigo > p.peac_eacs_codigo or 
                (p0.peac_eacs_codigo = p.peac_eacs_codigo and p0.fecha_registro > p.fecha_registro))
      left join av30_general.rol_cambio_comuna rcc
            on rcc.cod_comuna_cnp = p.comuna
           and rcc.manzana_cnp = p.manzana
           and rcc.num_predio_cnp = p.predio
     where p.comuna = p_cod_comuna_cnp
       -- and (e.procesa_solo_sne = 0 or p.rol = sne.rol)
       and p.rol_padre is not null
       and p0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios, insert 2');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios, update av30_catastro.predio.avaluo_exento');

    -- TODO: ojo, el catastro esta en la moneda del EAC base, no la del EAC
    --       (la simulacion esta en moneda EAC), asi que hay que hacer join
    --       con moneda del EAC base (queda pendiente, dado que en esta vuelta es lo mismo)
    update av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id
           and p.cod_comuna = p_cod_comuna_cnp
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = e.moneda
           and ipc.moneda2 = p.moneda_avaluo_exento_dw
       set p.avaluo_exento = p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1)
     where s.id = p_id_catastro;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios, update av30_catastro.predio.avaluo_exento');

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_cnp, 'cat_ins_predios');
end;
//

delimiter ;
