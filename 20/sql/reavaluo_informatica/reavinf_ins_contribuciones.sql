-- reavinf_ins_contribuciones: insert contribuciones (reavaluo informatica)

use avaluo20;

delimiter ;
drop procedure if exists reavinf_ins_contribuciones;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_ins_contribuciones(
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

        insert into avaluo20.contribucion(
               id_simulacion,
               rol,
               cod_comuna,
               manzana,
               num_predio,
               ano_vigencia_desde,
               cod_destino,
               avaluo_total_anterior,
               avaluo_exento_anterior,
               avaluo_exento_anterior_ajustado,
               avaluo_afecto_anterior,
               avaluo_total,
               avaluo_exento,
               avaluo_afecto,
               cuota_neta_anterior,
               cuota_adicional_anterior,
               cuota_sobretasa_anterior,
               cuota_sobretasa_0275_anterior,
               cuota_comparacion,
               cuota_base_anterior,
               cuota_base_anterior_ind,
               cuota_anterior,
               concepto_giro_anterior,
               cuota_sin_benef_alza_gradual,
               cuota_adicional,
               cuota_sobretasa_ext,
               cuota_neta_bam,
               cuota_neta1_ext,
               cuota1_concepto,
               cuota1_ext,
               cuota_neta2_ext,
               cuota2_concepto,
               cuota2_ext)
        select p_id_simulacion,
               coalesce(concat(c.cnt_comuna_cnp, c.cnt_manzana_cnp, c.cnt_predio_cnp),
                        rcc.rol_cnp, 
                        concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual)),
               c.cnt_comuna_actual,
               c.cnt_manzana_actual,
               c.cnt_predio_actual,               
               p.ano_vigencia_desde,
               c.cnt_cod_dst,
               c.cnt_pre_avl_total,
               c.cnt_pre_avl_exento,
               c.cnt_pre_avl_exe_ajus,
               c.cnt_pre_avl_afecto,
               c.cnt_reav_avl_total,
               c.cnt_reav_avl_exento,
               c.cnt_reav_avl_afecto,
               c.cnt_pre_neta,
               c.cnt_pre_adic,
               c.cnt_pre_sobretasa,
               c.cnt_pre_st_0275,
               c.cnt_pre_cuota_compara,
               c.cnt_pre_cbase,
               c.cnt_ind_cbase,
               c.cnt_pre_tot_pago,
               c.cnt_pre_concepto,
               c.cnt_reav1_tot_sinb,
               c.cnt_reav1_adic,
               c.cnt_reav1_sobretasa,
               c.cnt_contrib_bam,
               c.cnt_reav1_neta,
               c.cnt_reav1_concepto,
               c.cnt_reav1_tot_pago,
               c.cnt_reav2_neta,
               c.cnt_reav2_concepto,
               c.cnt_reav2_tot_pago
          from avaluo20_stage.stg_contribucion c
          left join avaluo20.rol_cambio_comuna rcc
                on rcc.rol_actual = concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual)
          left join avaluo20.predio p
                on p.id_simulacion = p_id_simulacion
               and p.rol = coalesce(concat(c.cnt_comuna_cnp, c.cnt_manzana_cnp, c.cnt_predio_cnp),
                                    rcc.rol_cnp, 
                                    concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual))
         where c.cnt_comuna_actual = l_cod_comuna;
 
        insert into avaluo20.log(texto) values(concat('insert into avaluo20.contribucion realizado, comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;
end;
//

delimiter ;
