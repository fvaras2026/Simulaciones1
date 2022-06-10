use avaluo20;

delimiter ;
drop procedure if exists cat_ins_predios;
drop procedure if exists cat_ins_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_predios(
    p_id_simulacion int
)
modifies sql data
proc_label:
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

    if tarea_cerrada(p_id_simulacion, '0', 'cat_ins_predios') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_simulacion, '0', 'cat_ins_predios');

    open l_cur_comuna;
    read_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call cat_ins_predios_comuna(p_id_simulacion, l_cod_comuna);

        insert into log(id_simulacion, texto) values(p_id_simulacion, concat('insert into predio realizado para comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'cat_ins_predios() realizado');
    call cierra_tarea(p_id_simulacion, '0', 'cat_ins_predios');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_predios_comuna(
    p_id_simulacion int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_simulacion, p_cod_comuna_cnp, 'cat_ins_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_simulacion, p_cod_comuna_cnp, 'cat_ins_predios_comuna');

    insert into predio(
           id_simulacion,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           rol_padre,
           eac_base,
           tipo,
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
           fin_sobretasa,
           tasa_menor,
           tasa_mayor,

           -- otros
           factor_avaluo_global,
           hay_reavaluo,
           hay_sobretasa
           )
    select p_id_simulacion,
           concat(p.de_cmn_cnp, p.de_mnz_cnp, p.de_prd_cnp) as rol,
           coalesce(rcc.cod_comuna_actual, p.de_cmn_cnp),
           coalesce(rcc.manzana_actual, p.de_mnz_cnp),
           coalesce(rcc.num_predio_actual, p.de_prd_cnp),
           case when p.de_rol_cnp_padre != '000000000000000' then p.de_rol_cnp_padre else null end,
           p.de_cod_eac,
           case when p.de_ind_es_bcm    = 'S' then 'BC'
                when p.de_ind_prd_padre = 'S' then 'RP'
                when p.de_eac_padre <> '00'   then 'PA'
                else 'RI' 
           end,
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
           nullif(p.de_cod_exen_1, '000') de_cod_exen_1,
           nullif(p.de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
           nullif(p.de_cod_exen_2, '000') de_cod_exen_2,
           nullif(p.de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
           p.de_otro,
           coalesce(p.de_mon_avl_ter, 0),
           coalesce(p.de_mon_avl_con, 0),
           coalesce(p.de_mon_avl_glo, 0),
           coalesce(p.de_mon_avl_tot, 0),
           coalesce(p.de_mon_avl_exe, 0),
           p.de_tip_anul_sobret,
           p.de_ind_abandono,
           p.de_per_ini_stasa,
           p.de_ia_per_term,
           s.tasa_menor,
           s.tasa_mayor,

           -- otros
           1, -- factor avaluo global
           0, -- hay reavaluo
           0  -- hay sobretasa
      from avaluo20_stage.stg_predio p
      join simulacion s
            on s.id = p_id_simulacion
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.cod_comuna_cnp = p.de_cmn_cnp
           and rcc.manzana_cnp = p.de_mnz_cnp
           and rcc.num_predio_cnp = p.de_prd_cnp
     where p.de_cmn_cnp = p_cod_comuna_cnp;

    call cierra_tarea(p_id_simulacion, p_cod_comuna_cnp, 'cat_ins_predios_comuna');
end;
//

delimiter ;
