use avaluo20;

delimiter ;
drop procedure if exists insert_predios;

delimiter //
create 
-- definer = jnavarro 
procedure insert_predios(
    p_id_simulacion int
)
modifies sql data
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
    
    open l_cur_comuna;
    read_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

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

               -- otros
               factor_avaluo_global,
               hay_reavaluo,
               hay_sobretasa
               )
        select p_id_simulacion,
               concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp) as rol,
               de_cmn_cnp,
               de_mnz_cnp,
               de_prd_cnp,
               case when de_rol_cnp_padre != '000000000000000' then de_rol_cnp_padre else null end,
               de_cod_eac,
               case when de_ind_es_bcm    = 'S' then 'BC'
                    when de_ind_prd_padre = 'S' then 'RP'
                    when de_eac_padre <> '00'   then 'PA'
                    else 'RI' 
               end,
               case when de_ind_tiene_bcm = 'S' then 1 
                    else null 
               end,
               de_area_homogenea,
               de_cod_dst,
               de_ubc,
               de_sup_terreno,
               nullif(ano_vigencia_desde, 0),
               nullif(ano_vigencia_hasta, 0),
               de_piso_max,
               nullif(de_cod_exen_1, '000') de_cod_exen_1,
               nullif(de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
               nullif(de_cod_exen_2, '000') de_cod_exen_2,
               nullif(de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
               de_otro,
               coalesce(de_mon_avl_ter, 0),
               coalesce(de_mon_avl_con, 0),
               coalesce(de_mon_avl_glo, 0),
               coalesce(de_mon_avl_tot, 0),
               coalesce(de_mon_avl_exe, 0),
               de_tip_anul_sobret,
               de_ind_abandono,
               de_per_ini_stasa,
               de_ia_per_term,

               -- otros
               1, -- factor avaluo global
               0, -- hay reavaluo
               0  -- hay sobretasa
          from avaluo20_stage.stg_predio
         where de_cmn_cnp = l_cod_comuna;
 
        insert into log(texto) values(concat('insert into predio realizado para comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(texto) values('insert_predios() realizado');
    commit;
end;
//

delimiter ;
