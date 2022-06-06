-- reavinf_ins_lineas: insert lineas (reavaluo informatica)

use avaluo20;

delimiter ;
drop procedure if exists reavinf_ins_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_ins_lineas(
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
        and cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
    order by cod_comuna;
    
    declare continue handler for not found set l_done = true;
    
    select coalesce(max(l.cod_comuna), '0')
      from linea l
     where l.id_simulacion = p_id_simulacion
      into l_cod_comuna_cargado;

    open l_cur_comuna;
    read_loop:
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into linea(
               id_simulacion,
               eac_base,
               rol,
               cod_comuna,
               manzana,
               num_predio,
               tipo,
               num_linea,
               ano_construccion,
               cod_ah,
               cod_destino_predio,
               cod_destino,
               cod_clase_catastro,
               calidad_catastro,
               superficie,
               numero_piso,
               frente,
               fondo_ext,
               factor_frente_fondo_ext,
               factor_superficie_ext,
               cod_excepcion_ext,
               factor_excepcion_ext,
               factor_altura_ext,
               factor_guia_terreno_ext,
               factor_corrector_terreno_ext,
               factor_depreciacion_ext,
               factor_guia_comercial_ext,
               factor_corrector_comercial_ext,
               factor_otros_ext,
               cod_condicion,
               avaluo_ext

               /*
               -- columnas aun no manejadas
               dec_cod_est_cons_agr,
               des_tipo_lna_trr,
               des_cod_sec_cmn_agr,
               des_cod_tip_exn,
               des_cod_suelo,
               det_ind_geo,
               det_cfc_uso_exclu
               */
               )
        select p_id_simulacion,
               l.dec_cod_eac,
               concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) as rol,
               p.cod_comuna,
               p.manzana,
               p.num_predio,
               case when l.dec_tipo_lin = 'C' then 'CO' else 'TN' end as tipo,
               l.dec_nro,
               l.dec_ano_cons,
               l.det_cod_ah,
               p.cod_destino,
               l.dec_cod_dst,
               l.dec_cod_cls_cons,
               convert(l.dec_cod_cld_cons, decimal(2,0)) calidad, 
               coalesce(case when l.dec_tipo_lin = 'C' then 
                   cast(coalesce(case when l.dec_sup_vol regexp '^[0-9,.]+$' = 0 then '0' else l.dec_sup_vol end, '0') as decimal(11,2)) 
                   else l.des_sup end, 0) as superficie,
               convert(l.dec_nro_piso, decimal(3,0)) numero_piso,
               l.det_frn,
               convert(l.det_fondo, decimal(9,0)) fondo,
               l.det_aj_ff,
               l.det_aj_sup,
               l.det_aj_cod_excep,
               l.det_aj_fac_excep,
               l.det_aj_alt,
               l.det_cfc_gui,
               l.det_cfc_crr,
               l.dec_cfc_dep,
               l.dec_cfc_gui_cmr,
               l.dec_cfc_crr_cmr,
               l.dec_cfc_otro,
               l.dec_cod_cnd_esp,
               l.dec_avaluo

               /*
               -- columnas aun no manejadas
               dec_cod_est_cons_agr,
               des_tipo_lna_trr,
               des_cod_sec_cmn_agr,
               des_cod_tip_exn,
               des_cod_suelo,
               det_ind_geo,
               det_cfc_uso_exclu
               */
          from avaluo20_stage.stg_sim_linea l
          join avaluo20.predio p
                on p.id_simulacion = p_id_simulacion
               and p.rol = concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) 
         where l.dec_cmn_cnp = l_cod_comuna;

        insert into avaluo20.log(texto) values(concat('insert into avaluo20.linea realizado para comuna ', l_cod_comuna));
        commit;
    end loop;
    
    close l_cur_comuna;

    -- para predios con superficie null
    update avaluo20.predio p
       set p.superficie = (select coalesce(sum(l.superficie), 0)
                             from linea l
                            where l.id_simulacion = p_id_simulacion
                              and l.rol = p.rol
                              and l.tipo_terreno = 1)
     where p.id_simulacion = p_id_simulacion
       and p.superficie is null;
 
    insert into avaluo20.log(texto) values('update predio set superficie=... where superficie is null');
    commit;
end;
//

delimiter ;
