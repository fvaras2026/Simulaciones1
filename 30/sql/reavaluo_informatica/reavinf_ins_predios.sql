insert into av30_catastro.predio (
       id_catastro,
       rol,
       tipo,
       cod_comuna,
       manzana,
       num_predio,
       rol_padre,
       tiene_bien_comun,
       cod_destino,
       cod_ubicacion,
       superficie,
       superficie_terreno,
       ano_vigencia_desde,
       ano_vigencia_hasta,
       anulacion_sobretasa,
       tipo_abandono,
       inicio_sobretasa,
       fin_periodo
)
select r.id_catastro,
       concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp) as rol,
       case when s.de_ind_es_bcm    = 'S' then 'BC'
            when s.de_ind_prd_padre = 'S' then 'RP'
            when s.de_eac_padre <> '00'   then 'PA'
            else 'RI' 
       end,
       coalesce(rcc.cod_comuna_actual, s.de_cmn_cnp),
       coalesce(rcc.manzana_actual, s.de_mnz_cnp),
       coalesce(rcc.num_predio_actual, s.de_prd_cnp),
       s.de_rol_cnp_padre,
       s.de_ind_tiene_bcm,
       s.de_cod_dst,
       s.de_ubc,
       s.de_sup_terreno,
       s.de_sup_terreno,
       s.ano_vigencia_desde,
       s.ano_vigencia_hasta,
       s.de_tip_anul_sobret,
       s.de_ind_abandono,
       s.de_per_ini_stasa,
       s.de_ia_per_term
  from av30_stage.simpreeac s
  left join av30_general.rol_cambio_comuna rcc
        on rcc.cod_comuna_cnp = s.de_cmn_cnp
       and rcc.manzana_cnp = s.de_mnz_cnp
       and rcc.num_predio_cnp = s.de_prd_cnp
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360;

insert into av30_simulacion.predio(
       id_proceso,
       rol,
       tipo,
       cod_comuna,
       cod_ubicacion
)
select r.id,
       concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp) as rol,
       case when s.de_ind_es_bcm    = 'S' then 'BC'
            when s.de_ind_prd_padre = 'S' then 'RP'
            when s.de_eac_padre <> '00'   then 'PA'
            else 'RI' 
       end,
       coalesce(rcc.cod_comuna_actual, s.de_cmn_cnp),
       s.de_ubc
  from av30_stage.simpreeac s
  left join av30_general.rol_cambio_comuna rcc
        on rcc.cod_comuna_cnp = s.de_cmn_cnp
       and rcc.manzana_cnp = s.de_mnz_cnp
       and rcc.num_predio_cnp = s.de_prd_cnp
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360;

insert into av30_simulacion.predio_avaluo(
       id_proceso,
       rol,
       tipo,
       avaluo_lineas_terreno,
       avaluo_lineas_construccion,
       avaluo_global,
       avaluo_calc
)
select r.id,
       concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp) as rol,
       case when s.de_ind_es_bcm    = 'S' then 'BC'
            when s.de_ind_prd_padre = 'S' then 'RP'
            when s.de_eac_padre <> '00'   then 'PA'
            else 'RI' 
       end,
       coalesce(s.de_mon_avl_ter, 0),
       coalesce(s.de_mon_avl_con, 0),
       coalesce(s.de_mon_avl_glo, 0),
       coalesce(s.de_mon_avl_tot, 0)
  from av30_stage.simpreeac s
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360;

insert into av30_simulacion.predio_avaluo_exento(
       id_proceso,
       rol,
       avaluo_exento
)
select r.id,
       concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp) as rol,
       coalesce(s.de_mon_avl_exe, 0)
  from av30_stage.simpreeac s
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360
 where s.de_mon_avl_exe > 0;

/*
-- reavinf_ins_predios: insert predios (reavaluo informatica)

delimiter ;
drop procedure if exists avaluo30.reavinf_ins_predios;
drop procedure if exists avaluo30.reavinf_ins_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.reavinf_ins_predios(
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
    
    if tarea_cerrada(p_id_proceso, '0', 'reavinf_ins_predios') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'reavinf_ins_predios');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not avaluo30.comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call avaluo30.reavinf_ins_predios_comuna(p_id_proceso, l_cod_comuna);

        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'reavinf_ins_predios');
    commit;

    /*
	-- se actualiza cuota_comparacion y hay_sobretasa,
	-- para dejar preparado el calculo de contribuciones
	-- variando las tasas
	call prepara_calculo_contribuciones2(p_id_proceso);
	*/
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.reavinf_ins_predios_comuna(
    p_id_proceso int,
    p_cod_comuna_cnp int
)
modifies sql data
begin
    insert into predio(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           rol_padre,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_ah_anterior,
           
           -- TODO: Revisar que este bien cargar este dato en la simulacion, antes no se hacia.
           --       No se hacia por herencia de la carga para el procesamiento
           --       (la especificacion indica que no se cargue el dato desde el catastro).
           --       Pero aqui se esta cargando el resultado de la simulacion de informatica
           --       (no el dato del catastro), y no para procesar sino para presentar.
           --       Suponemos que en este caso el dato debe cargarse, hay que confirmar.
           cod_ah,
           
           cod_destino,
           cod_ubicacion,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           -- factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           -- factor_exencion2,
           otro,
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior_ext,
           avaluo_exento_anterior_ext,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_total_ext,
           avaluo_exento_ext,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo,

           -- otros
           factor_avaluo_global,
           hay_reavaluo,
           hay_sobretasa
           )
    select p_id_proceso,
           concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp) as rol,
           coalesce(rcc.cod_comuna_actual, s.de_cmn_cnp),
           coalesce(rcc.manzana_actual, s.de_mnz_cnp),
           coalesce(rcc.num_predio_actual, s.de_prd_cnp),
           case when s.de_rol_cnp_padre != '000000000000000' then s.de_rol_cnp_padre else null end,
           p.eac_base,
           case when s.de_ind_es_bcm    = 'S' then 'BC'
                when s.de_ind_prd_padre = 'S' then 'RP'
                when s.de_eac_padre <> '00'   then 'PA'
                else 'RI' 
           end,
           case when s.de_ind_tiene_bcm = 'S' then 1 
                else null 
           end,
           p.cod_ah,            -- cod_ah_anterior
           s.de_area_homogenea, -- cod_ah
           s.de_cod_dst,
           s.de_ubc,
           s.de_sup_terreno,
           nullif(s.ano_vigencia_desde, 0),
           nullif(s.ano_vigencia_hasta, 0),
           s.de_piso_max,
           nullif(s.de_cod_exen_1, '000') de_cod_exen_1,
           nullif(s.de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
           -- coalesce(porc_exe_1 / 100.0, 0),
           nullif(s.de_cod_exen_2, '000') de_cod_exen_2,
           nullif(s.de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
           -- coalesce(porc_exe_2 / 100.0, 0),
           s.de_otro,
           round(e.factor_actualizacion * p.avaluo_terreno),      -- avaluo terreno anterior
           round(e.factor_actualizacion * p.avaluo_construccion), -- avaluo construccion anterior
           round(e.factor_actualizacion * p.avaluo_total),        -- avaluo total anterior
           round(e.factor_actualizacion * p.avaluo_exento),       -- avaluo exento anterior
           coalesce(s.de_mon_avl_ter, 0),
           coalesce(s.de_mon_avl_con, 0),
           coalesce(s.de_mon_avl_glo, 0),
           coalesce(s.de_mon_avl_tot, 0),
           coalesce(s.de_mon_avl_exe, 0),
           s.de_tip_anul_sobret,
           s.de_ind_abandono,
           s.de_per_ini_stasa,
           s.de_ia_per_term,

           -- otros
           e.factor_avaluo_global,
           0, -- hay reavaluo
           0  -- hay sobretasa
      from av30_stage.simpreeac s
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.cod_comuna_cnp = s.de_cmn_cnp
           and rcc.manzana_cnp = s.de_mnz_cnp
           and rcc.num_predio_cnp = s.de_prd_cnp
      join avaluo20.proceso r -- simulacion reavaluo
            on r.id = p_id_proceso
      join avaluo20.proceso c -- catastro
            on c.id = r.id_catastro
      join avaluo20.predio p
            on p.id_proceso = c.id
           and p.rol = concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp)
      join avaluo20.eac_base e 
            on e.id_proceso = p_id_proceso
           and e.eac_base = p.eac_base
           and e.eac = r.eac
     where s.de_cmn_cnp = p_cod_comuna_cnp;
end;
//

delimiter ;
*/