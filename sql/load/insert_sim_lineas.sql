delimiter ;
drop procedure if exists insert_sim_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure insert_sim_lineas(
    p_id_simulacion int
)
modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_cod_comuna_cargado varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      where cod_comuna > l_cod_comuna_cargado
    /*
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
    */
    ;
    
    declare continue handler for not found set l_done = true;
    
    select coalesce(max(l.cod_comuna), '0')
      from sim_linea l
     where l.id_simulacion = p_id_simulacion
      into l_cod_comuna_cargado;

    open l_cur_comuna;
    read_loop:
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into sim_linea(
               id_simulacion,
               eac,
               rol,
               tipo,
               num_linea,
               ano_construccion,
               cod_comuna,
               cod_ah,
               cod_destino,
               cod_clase_catastro,
               calidad_catastro,
               superficie,
               numero_piso,
               frente,
               fondo_externo,
               factor_frente_fondo,
               factor_superficie_general,
               cod_excepcion_particular,
               factor_excepcion_particular,
               factor_altura,
               factor_terreno_externo,
               factor_guia_terreno,
               factor_depreciacion,
               factor_guia_comercial,
               factor_corrector_comercial,
               -- factor_comunal,
               factor_otros,
               cod_condicion,
               avaluo_externo,

               -- columnas aun no manejadas
               dec_cod_est_cons_agr,
               des_tipo_lna_trr,
               des_cod_sec_cmn_agr,
               des_cod_tip_exn,
               des_cod_suelo,
               det_ind_geo,
               det_cfc_uso_exclu
               )
        select p_id_simulacion,
               dec_cod_eac,
               concat(dec_cmn_cnp, dec_mnz_cnp, dec_prd_cnp) as rol,
               case when dec_tipo_lin = 'C' then 'CO' else 'TN' end as tipo,
               dec_nro,
               dec_ano_cons,
               dec_cmn_cnp, -- TODO: obtener comuna actual!
               det_cod_ah,
               dec_cod_dst,
               dec_cod_cls_cons,
               convert(dec_cod_cld_cons, decimal(2,0)) calidad,
               coalesce(case when dec_tipo_lin = 'C' then 
                   cast(coalesce(case when dec_sup_vol regexp '^[0-9,.]+$' = 0 then '0' else dec_sup_vol end, '0') as decimal(11,2)) 
                   else des_sup end, 0) as superficie,
               convert(dec_nro_piso, decimal(3,0)) numero_piso,
               det_frn,
               convert(det_fondo, decimal(9,0)) fondo,
               coalesce(det_aj_ff, 1),
               coalesce(det_aj_sup, 1),
               det_aj_cod_excep,
               det_aj_fac_excep,
               coalesce(det_aj_alt, 1),
               det_cfc_crr,
               coalesce(det_cfc_gui, 1),
               dec_cfc_dep,
               dec_cfc_gui_cmr,
               dec_cfc_crr_cmr,
               dec_cfc_otro,
               dec_cod_cnd_esp,
               dec_avaluo,

               -- columnas aun no manejadas
               dec_cod_est_cons_agr,
               des_tipo_lna_trr,
               des_cod_sec_cmn_agr,
               des_cod_tip_exn,
               des_cod_suelo,
               det_ind_geo,
               det_cfc_uso_exclu
          from stg_sim_linea
         where dec_cmn_cnp = l_cod_comuna;

        insert into log(texto) values(concat('insert into sim_linea realizado para comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;
end;
//

delimiter ;
