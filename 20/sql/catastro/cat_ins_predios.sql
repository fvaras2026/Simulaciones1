use avaluo20;

delimiter ;
drop procedure if exists cat_ins_predios;
drop procedure if exists cat_ins_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_predios(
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

    if tarea_cerrada(p_id_proceso, '0', 'cat_ins_predios') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'cat_ins_predios');

    -- TODO: averiguar si hay datos en stg_predio_csv,
    --       si fuese asi, invocar a cat_ins_predios_comuna_csv
    
    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_ins_predios_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'cat_ins_predios');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_predios_comuna(
    p_id_proceso int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_comuna');

    -- insert de predios, omitiendo hijos (que se insertan posteriormente)
    
    call inicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_comuna, insert 1');

    insert into predio(
           id_proceso,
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
           tiene_bien_comun,
           cod_ah,
           cod_destino,
           cod_ubicacion,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           cod_exencion2,
           ano_exencion2,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_total_ext,
           avaluo_exento_ext,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo,
           tasa_menor,
           tasa_mayor,

           -- otros
           factor_avaluo_global,
           hay_reavaluo,
           hay_sobretasa
           )
    select p_id_proceso,
           p.rol,
           coalesce(rcc.cod_comuna_actual, p.comuna),
           coalesce(rcc.manzana_actual, p.manzana),
           coalesce(rcc.num_predio_actual, p.predio),
           -- case when p.de_rol_cnp_padre != '000000000000000' then p.de_rol_cnp_padre else null end,
           p.de_cod_eac,
           case when p.de_ind_es_bcm    = 'S' then 'BC'
                when p.de_ind_prd_padre = 'S' then 'RP'
                else 'RI' 
           end,
           pe.direccion,
           pe.nombre_propietario,
           concat(pe.rut_propietario, '-', pe.dv_propietario),
           case when p.de_ind_tiene_bcm = 'S' then 1 
                else null 
           end,
           p.de_area_homogenea,
           p.de_cod_dst,
           p.de_ubc,
           p.de_sup_terreno,
           nullif(p.ano_vigencia_desde, 0),
           nullif(p.ano_vigencia_hasta, 0),
           p.de_piso_max,
           nullif(lpad(p.de_cod_exen_1, 3, '0'), '000') de_cod_exen_1,
           nullif(p.de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
           nullif(lpad(p.de_cod_exen_2, 3, '0'), '000') de_cod_exen_2,
           nullif(p.de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
           p.de_otro,
           coalesce(p.de_mon_avl_ter, 0),
           coalesce(p.de_mon_avl_con, 0),
           coalesce(p.de_mon_avl_glo, 0),
           coalesce(p.de_mon_avl_tot, 0),
           coalesce(p.de_mon_avl_exe, 0),
           p.de_tip_anul_sobret,
           p.de_ind_abandono,
           cast(p.de_per_ini_stasa as unsigned),
           cast(p.de_ia_per_term as unsigned),
           coalesce(tc.tasa1, th.tasa1, t.tasa1),
           coalesce(tc.tasa1, th.tasa2, t.tasa1),
           -- otros
           e.factor_avaluo_global,
           0, -- hay reavaluo
           0  -- hay sobretasa
      from avaluo20_stage.stg_predio p
      join avaluo20_stage.stg_predio_ext pe
            on pe.rol = p.rol
      join avaluo20.proceso pr
            on pr.id = p_id_proceso
      join avaluo20.eac_base e
            on e.id_proceso = p_id_proceso
           and e.eac_base = p.de_cod_eac
           and e.eac = pr.eac 
      -- left join avaluo20.brtmpnosne sne
      join avaluo20.brtmpnosne sne
            on sne.id_proceso = pr.id
           and sne.rol = p.rol
      left join avaluo20.proceso_tasa_2 tc
            on tc.id_proceso = p_id_proceso
           and tc.es_final = 1
           and tc.cod_comuna = p.comuna
      left join avaluo20.proceso_tasa_2 th
            on th.id_proceso = p_id_proceso
           and th.es_final = 1
           and th.cod_destino = 'H'
           and th.cod_destino = p.de_cod_dst
      left join avaluo20.proceso_tasa_2 t
            on t.id_proceso = p_id_proceso
           and t.es_final = 1
           and t.cod_comuna is null
           and t.cod_destino is null
           and p.de_cod_dst != 'H'
      left join avaluo20_stage.stg_predio p0
            on p0.rol = p.rol
           and (p0.de_cod_eac > p.de_cod_eac or 
                (p0.de_cod_eac = p.de_cod_eac and p0.fecha_carga_dw > p.fecha_carga_dw))
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.cod_comuna_cnp = p.comuna
           and rcc.manzana_cnp = p.manzana
           and rcc.num_predio_cnp = p.predio
     where p.comuna = p_cod_comuna_cnp
       -- and (pr.procesa_solo_sne = 0 or p.rol = sne.rol)
       and coalesce(p.de_eac_padre, '00') = '00' -- se omiten los hijos en primera parte
       and p0.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_comuna, insert 1');

    -- insert de predios hijos

    call inicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_comuna, insert 2');

    insert into predio(
           id_proceso,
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
           tiene_bien_comun,
           cod_ah,
           cod_destino,
           cod_ubicacion,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           cod_exencion2,
           ano_exencion2,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_total_ext,
           avaluo_exento_ext,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo,
           tasa_menor,
           tasa_mayor,

           -- otros
           factor_avaluo_global,
           hay_reavaluo,
           hay_sobretasa
           )
    select p_id_proceso,
           p.rol,
           coalesce(rcc.cod_comuna_actual, p.comuna),
           coalesce(rcc.manzana_actual, p.manzana),
           coalesce(rcc.num_predio_actual, p.predio),
           case when p.de_rol_cnp_padre != '000000000000000' then p.de_rol_cnp_padre else null end,
           p.de_cod_eac,
           'PA', -- tipo
           pe.direccion,
           pe.nombre_propietario,
           concat(pe.rut_propietario, '-', pe.dv_propietario),
           pe.direccion_postal,
           pe.cod_comuna_postal,
           case when p.de_ind_tiene_bcm = 'S' then 1 
                else null 
           end,
           p.de_area_homogenea,
           p.de_cod_dst,
           p.de_ubc,
           p.de_sup_terreno,
           nullif(p.ano_vigencia_desde, 0),
           nullif(p.ano_vigencia_hasta, 0),
           p.de_piso_max,
           nullif(lpad(p.de_cod_exen_1, 3, '0'), '000') de_cod_exen_1,
           nullif(p.de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
           nullif(lpad(p.de_cod_exen_2, 3, '0'), '000') de_cod_exen_2,
           nullif(p.de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
           p.de_otro,
           coalesce(p.de_mon_avl_ter, 0),
           coalesce(p.de_mon_avl_con, 0),
           coalesce(p.de_mon_avl_glo, 0),
           coalesce(p.de_mon_avl_tot, 0),
           coalesce(p.de_mon_avl_exe, 0),
           p.de_tip_anul_sobret,
           p.de_ind_abandono,
           cast(p.de_per_ini_stasa as unsigned),
           cast(p.de_ia_per_term as unsigned),
           coalesce(tc.tasa1, th.tasa1, t.tasa1),
           coalesce(tc.tasa1, th.tasa2, t.tasa1),
           -- otros
           e.factor_avaluo_global,
           0, -- hay reavaluo
           0  -- hay sobretasa
      from avaluo20_stage.stg_predio p
      join avaluo20_stage.stg_predio_ext pe
            on pe.rol = p.rol
      join avaluo20.proceso pr
            on pr.id = p_id_proceso
      join avaluo20.eac_base e
            on e.id_proceso = p_id_proceso
           and e.eac_base = p.de_cod_eac
           and e.eac = pr.eac 
      -- left join avaluo20.brtmpnosne sne
      join avaluo20.brtmpnosne sne
            on sne.id_proceso = pr.id
           and sne.rol = p.de_rol_cnp_padre
      left join avaluo20.proceso_tasa_2 tc
            on tc.id_proceso = p_id_proceso
           and tc.es_final = 1
           and tc.cod_comuna = p.comuna
      left join avaluo20.proceso_tasa_2 th
            on th.id_proceso = p_id_proceso
           and th.es_final = 1
           and th.cod_destino = 'H'
           and th.cod_destino = p.de_cod_dst
      left join avaluo20.proceso_tasa_2 t
            on t.id_proceso = p_id_proceso
           and t.es_final = 1
           and t.cod_comuna is null
           and t.cod_destino is null
           and p.de_cod_dst != 'H'
      left join avaluo20_stage.stg_predio p0
            on p0.rol = p.rol
           and (p0.de_cod_eac > p.de_cod_eac or 
                (p0.de_cod_eac = p.de_cod_eac and p0.fecha_carga_dw > p.fecha_carga_dw))
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.cod_comuna_cnp = p.comuna
           and rcc.manzana_cnp = p.manzana
           and rcc.num_predio_cnp = p.predio
     where p.comuna = p_cod_comuna_cnp
       -- and (pr.procesa_solo_sne = 0 or p.rol = sne.rol)
       and p.de_eac_padre <> '00' -- solo hijos
       and p0.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_comuna, insert 2');

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_comuna');
end;
//

delimiter ;
