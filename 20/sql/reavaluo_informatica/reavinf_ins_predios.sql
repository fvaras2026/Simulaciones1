-- reavinf_ins_predios: insert predios (reavaluo informatica)

use avaluo20;

delimiter ;
drop procedure if exists reavinf_ins_predios;
drop procedure if exists reavinf_ins_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_ins_predios(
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
    
    if tarea_finalizada(p_id_simulacion, '0', 'reavinf_ins_predios') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_simulacion, '0', 'reavinf_ins_predios');

    open l_cur_comuna;
    read_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call reavinf_ins_predios_comuna(p_id_simulacion, l_cod_comuna);

        insert into log(id_simulacion, texto) values(p_id_simulacion, concat('insert into avaluo20.predio realizado para comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(texto) values('insert_reav_inf_predios() realizado');
    call finaliza_tarea(p_id_simulacion, '0', 'reavinf_ins_predios');
    commit;

    /*
	-- se actualiza cuota_comparacion y hay_sobretasa,
	-- para dejar preparado el calculo de contribuciones
	-- variando las tasas
	call prepara_calculo_contribuciones2(p_id_simulacion);
	*/
end;
//

create 
-- definer = jnavarro 
procedure reavinf_ins_predios_comuna(
    p_id_simulacion int,
    p_cod_comuna_cnp int
)
modifies sql data
begin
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
           fin_sobretasa,

           -- otros
           factor_avaluo_global,
           hay_reavaluo,
           hay_sobretasa
           )
    select p_id_simulacion,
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
           1, -- factor avaluo global
           0, -- hay reavaluo
           0  -- hay sobretasa
      from avaluo20_stage.stg_sim_predio s
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.cod_comuna_cnp = s.de_cmn_cnp
           and rcc.manzana_cnp = s.de_mnz_cnp
           and rcc.num_predio_cnp = s.de_prd_cnp
      join avaluo20.simulacion r -- simulacion reavaluo
            on r.id = p_id_simulacion
      join avaluo20.simulacion c -- simulacion catastro
            on c.simulacion = r.simulacion_catastro
           and c.origen = 'C' 
      join avaluo20.predio p
            on p.id_simulacion = c.id
           and p.rol = concat(s.de_cmn_cnp, s.de_mnz_cnp, s.de_prd_cnp)
      join avaluo20.eac_base e 
            on e.eac_base = p.eac_base
           and e.eac = r.eac
     where s.de_cmn_cnp = p_cod_comuna_cnp;
end;
//

delimiter ;
