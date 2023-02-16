delimiter ;
drop procedure if exists insert_sim_contribuciones;

delimiter //
create 
-- definer = jnavarro 
procedure insert_sim_contribuciones(
    p_id_simulacion int
)
modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    open l_cur_comuna;
    read_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        -- insert into predio
        insert into sim_contribuciones2(
               id_simulacion,
               rol,
               cnt_pre_avl_total,
               cnt_pre_avl_exento,
               cnt_pre_avl_afecto,
               cnt_pre_avl_exe_ajus,
               cnt_reav_avl_total,
               cnt_reav_avl_exento,
               cnt_reav_avl_afecto,
               cnt_pre_neta,
               cnt_pre_adic,
               cnt_pre_sobretasa,
               cnt_pre_st_0275,
               cnt_pre_cuota_compara,
               cnt_pre_cbase,
               cnt_ind_cbase,
               cnt_pre_tot_pago,
               cnt_pre_concepto,
               cont_sin_benef_alza_gradual,
               cont_adicional,
               cont_sobretasa_ext,
               cont_neta_bam,
               cont_neta_1_ext,
               cont_neta_2_ext,
               cont_cuota1_concepto,
               cont_cuota2_concepto,
               cuota1_ext,
               cuota2_ext)
        select p_id_simulacion,
               coalesce(rcc.rol_cnp, concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual)),
               c.cnt_pre_avl_total,
               c.cnt_pre_avl_exento,
               c.cnt_pre_avl_afecto,
               c.cnt_pre_avl_exe_ajus,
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
               c.cnt_reav2_neta,
               c.cnt_reav1_concepto,
               c.cnt_reav2_concepto,
               c.cnt_reav1_tot_pago,
               c.cnt_reav2_tot_pago
          from stg_contribucion c
          left join rol_cambio_comuna rcc
                on rcc.rol_actual = concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual)
         where c.cnt_comuna_actual = l_cod_comuna;
 
        insert into log(texto) values(concat('insert into sim_contribuciones2 realizado ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(texto) values('insert_sim_contribuciones() realizado');
    commit;
end;
//

delimiter ;
