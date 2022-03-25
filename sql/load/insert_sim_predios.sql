delimiter ;
drop procedure if exists insert_sim_predios;

delimiter //
create 
-- definer = jnavarro 
procedure insert_sim_predios(
    p_id_simulacion int
)
modifies sql data
begin
        insert into sim_predio(
               id_simulacion,
               rol,

               tipo,
               tiene_bien_comun,

               eac_base,
               -- tipo, -- pendiente
               cod_comuna,
               cod_ah,
               manzana,
               num_predio,
               rol_actual,
               cod_comuna_actual,
               manzana_actual,
               num_predio_actual,
               cod_destino,
               cod_ubicacion,
               superficie,
               ano_vigencia_desde,
               ano_vigencia_hasta,
               piso_maximo,
               cod_exencion1,
               ano_exencion1,
               factor_exencion1,
               cod_exencion2,
               ano_exencion2,
               factor_exencion2,
               avaluo_lineas_terreno,
               avaluo_lineas_construccion,
               avaluo_total_externo,
               avaluo_exento_externo,
               avaluo_global,
               factor_avaluo_global,
               
               -- otros
               tasa_menor_anterior,
               tasa_mayor_anterior,
               tasa_menor,
               tasa_mayor,
               avaluo_total_anterior,
               avaluo_exento_anterior,
               hay_reavaluo,
               anulacion_sobretasa,
               tipo_abandono,
               inicio_sobretasa,
               fin_sobretasa,
               hay_sobretasa
               )
        select p_id_simulacion,
               -- concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp) as rol,
               rol,

               case when de_ind_es_bcm    = 'S' then 'BC'
                    when de_ind_prd_padre = 'S' then 'RP'
                    when de_eac_padre <> '00'   then 'PA'
                    else 'RI' 
               end,
               case when de_ind_tiene_bcm = 'S' then 1 
                    else null 
               end,

               de_cod_eac,
               de_cmn_cnp,
               de_area_homogenea,
               de_mnz_cnp,
               de_prd_cnp,
               rol rol_actual,
               de_cmn_cnp cod_comuna_actual,
               de_mnz_cnp manzana_actual,
               de_prd_cnp num_predio_actual,
               -- tipo
               de_cod_dst,
               de_ubc,
               de_sup_terreno,
               /*
               substr(de_cod_per_vgn_ini, 1, 4),
               substr(de_cod_per_vgn_fin, 1, 4),
               */
               nullif(ano_vigencia_desde, 0),
               nullif(ano_vigencia_hasta, 0),
               de_piso_max,
               nullif(de_cod_exen_1, '000') de_cod_exen_1,
               nullif(de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
               coalesce(porc_exe_1 / 100.0, 0),
               nullif(de_cod_exen_2, '000') de_cod_exen_2,
               nullif(de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
               coalesce(porc_exe_2 / 100.0, 0),
               coalesce(de_mon_avl_ter, 0),
               coalesce(de_mon_avl_con, 0),
               coalesce(de_mon_avl_tot, 0),
               coalesce(de_mon_avl_exe, 0),
               coalesce(de_mon_avl_glo, 0),
               1,
               
               -- otros
               0, -- tasa menor anterior
               0, -- tasa mayor anterior
               0, -- tasa menor 
               0, -- tasa mayor
               0, -- avaluo total anterior
               0, -- avaluo exento anterior
               0, -- hay reavaluo
               de_tip_anul_sobret,
               de_ind_abandono,
               de_per_ini_stasa,
               de_ia_per_term,
               0  -- hay sobretasa
          from stg_sim_predio;

        insert into log(texto) values(concat('insert into sim_predio realizado'));
        commit;

    -- TODO: esto deberia ser parte del insert anterior! revisar!
    update sim_predio p
      join simulacion s on s.id = p.id_simulacion
      join predio_eac pea on pea.eac = s.eac and pea.rol = p.rol
       set p.eac_base = pea.eac_base
     where p.id_simulacion = p_id_simulacion;
 
    call insert_sim_predios_parte(p_id_simulacion);

	-- se actualiza cuota_comparacion y hay_sobretasa,
	-- para dejar preparado el calculo de contribuciones
	-- variando las tasas
	call prepara_calculo_contribuciones2(p_id_simulacion);
end;
//

delimiter ;
