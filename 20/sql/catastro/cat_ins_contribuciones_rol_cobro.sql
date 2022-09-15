use avaluo20;

delimiter ;
drop procedure if exists cat_ins_contribuciones_rol_cobro;
drop procedure if exists cat_ins_contribuciones_rol_cobro_pais;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_contribuciones_rol_cobro_pais(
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

    if tarea_cerrada(p_id_proceso, '0', 'cat_ins_contribuciones_rol_cobro_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'cat_ins_contribuciones_rol_cobro_pais');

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

        call cat_ins_contribuciones_rol_cobro(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'cat_ins_contribuciones_rol_cobro_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_contribuciones_rol_cobro(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'cat_ins_contribuciones_rol_cobro') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_contribuciones_rol_cobro');

    insert into avaluo20.contribucion(
           id_proceso,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           avaluo_total_anterior,
           avaluo_exento_anterior,
           avaluo_afecto_anterior,
           avaluo_exento_anterior_ajustado,
           avaluo_total,
           avaluo_exento,
           avaluo_afecto,
           cuota_neta_anterior,
           cuota_adicional_anterior,
           cuota_sobretasa_anterior,
           cuota_sobretasa_0275_anterior,
           cuota_comparacion_anterior,
           cuota_base_anterior,
           cuota_base_anterior_ind,
           cuota_anterior,
           concepto_giro_anterior,
           cuota_sin_benef_alza_gradual,
           cuota_adicional_calc,
           cuota_sobretasa_ext,
           cuota_sobretasa_0275,
           cuota_neta_bam,
           cuota_neta1_ext,
           cuota_neta2_ext,
           cuota1_concepto,
           cuota2_concepto,
           cuota1_ext,
           cuota2_ext,
           afecto,
           exento)
    select p_id_proceso,
           c.cnt_eac_origen,
           coalesce(rcc.rol_cnp, c.rol_actual),
           c.comuna_actual,
           c.manzana_actual,
           c.predio_actual,
           c.cnt_pre_avl_total,
           c.cnt_pre_avl_exento,
           c.cnt_pre_avl_afecto,
           c.cnt_pre_avl_exe_ajus,
           c.cnt_reav_avl_total,
           c.cnt_reav_avl_exento,
           c.cnt_reav_avl_total - c.cnt_reav_avl_exento,
           c.cnt_pre_neta,
           c.cnt_pre_adic,
           c.cnt_pre_sobretasa,
           c.cnt_pre_st_0275,
           c.cnt_pre_cuota_compara,
           c.cnt_pre_cbase,
           c.cnt_ind_cbase,
           c.cnt_pre_tot_pago,
           c.cnt_pre_concepto,
           coalesce(c.cnt_reav1_tot_sinb, 0),
           coalesce(c.cnt_reav1_adic, c.cnt_reav2_adic),
           coalesce(c.cnt_reav1_sobretasa, c.cnt_reav2_sobretasa),
           coalesce(c.cnt_reav1_st_0275, c.cnt_reav2_st_0275),
           c.cnt_contrib_bam,
           coalesce(c.cnt_reav1_neta, c.cnt_reav2_neta),
           c.cnt_reav2_neta,
           coalesce(c.cnt_reav1_concepto, c.concepto),
           c.cnt_reav2_concepto,
           coalesce(c.cnt_reav1_tot_pago, c.cnt_reav2_tot_pago),
           c.cnt_reav2_tot_pago,
           c.afecto,
           c.exento
      from avaluo20_stage.stg_contribucion c
      left join avaluo20_stage.stg_contribucion c0
            on c0.rol_actual = c.rol_actual
           and c0.cnt_eac_origen > c.cnt_eac_origen
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.rol_actual = c.rol_actual
     where c.comuna_actual = p_cod_comuna
       and c0.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_contribuciones_rol_cobro');
end;
//

delimiter ;
