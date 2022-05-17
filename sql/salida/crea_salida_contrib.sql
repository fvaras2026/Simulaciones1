delimiter ;
drop procedure if exists crea_salida_contrib;

delimiter //
create 
-- definer = jnavarro 
procedure crea_salida_contrib(
    p_id_simulacion int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
       /*
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado */
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    truncate table sal_contribucion;

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into sal_contribucion(
               id_simulacion_avaluo,
               id_simulacion_contrib,
               simulacion_avaluo,
               simulacion_contrib,
               tiempo,
               rol,
               rol_cnp,
               eac_base,
               tipo,
               cod_comuna,
               comuna,
               cod_direccion_regional,
               direccion_regional,
               cod_ah,
               manzana,
               num_predio,
               cod_destino,
               destino,
               ano_vigencia_desde,
               ano_vigencia_hasta,
               factor_exencion,
               cod_exencion,
               tasa_menor_anterior,
               tasa_mayor_anterior,
               tasa_menor,
               tasa_mayor,
               avaluo_terreno_anterior,
               avaluo_construccion_anterior,
               avaluo_total_anterior,
               avaluo_exento_anterior,
               avaluo_terreno_simulado,
               avaluo_construccion_simulado,
               avaluo_total_simulado,
               avaluo_exento_simulado,
               avaluo_terreno,
               avaluo_construccion,
               avaluo_total,
               avaluo_exento,
               hay_sobretasa,
               cuota_comparacion,
               cuota_base,
               cuota_sin_benef_alza_gradual,
               cont_adicional,
               cont_sobretasa,
               cont_concepto_anterior,
               cont_cuota1_concepto,
               cont_cuota2_concepto,
               cont_neta_1,
               cont_neta_2,
               cont_neta_8,
               hay_bam,
               cuota1,
               cuota2,
               cuota8,
               cont_neta_anterior,
               cont_neta_1_simulado,
               cont_neta_2_simulado,
               cuota_anterior,
               cuota1_simulado,
               cuota2_simulado
               )
        select sa.id,
               sc.id,
               concat(sa.origen, lpad(sa.simulacion, 3, '0')),
               concat(sc.origen, lpad(sc.simulacion, 3, '0')),
               'simulado' as tiempo,
               sp.rol_actual as rol,
               sp.rol as rol_cnp,
               sp.eac_base,
               pe.tipo,               
               c.cod_comuna,
               c.nombre_comuna as comuna,
               dr.cod_direccion_regional,
               dr.nombre_direccion_regional as direccion_regional,
               sp.cod_ah,
               sp.manzana_actual,
               sp.num_predio_actual,
               sp.cod_destino,
               d.descripcion as destino,
               sp.ano_vigencia_desde,
               sp.ano_vigencia_hasta,
               sp.factor_exencion,
               sp.cod_exencion,
               sp.tasa_menor_anterior,
               sp.tasa_mayor_anterior,
               sp.tasa_menor,
               sp.tasa_mayor,
               e.factor_actualizacion * pe.avaluo_terreno as avaluo_terreno_anterior,
               e.factor_actualizacion * pe.avaluo_construccion as avaluo_construccion_anterior,
               e.factor_actualizacion * pe.avaluo_total_anterior as avaluo_total_anterior,
               -- e.factor_actualizacion * pe.avaluo_exento_anterior as avaluo_exento_anterior,
               coalesce(sp.avaluo_exento_anterior_externo, e.factor_actualizacion * pe.avaluo_exento_anterior) as avaluo_exento_anterior,
               sp.avaluo_lineas_terreno as avaluo_terreno_simulado,
               sp.avaluo_lineas_construccion as avaluo_construccion_simulado,
               sp.avaluo_total as avaluo_total_simulado,
               sp.avaluo_exento as avaluo_exento_simulado,
               sp.avaluo_lineas_terreno,
               sp.avaluo_lineas_construccion,
               sp.avaluo_total,
               sp.avaluo_exento,
               co.hay_sobretasa,
               co.cnt_pre_cuota_compara, 
               null, -- co.cnt_pre_cbase,
               co.cont_sin_benef_alza_gradual,
               co.cont_adicional,
               co.cont_sobretasa,
               co.cnt_pre_concepto,
               co.cont_cuota1_concepto,
               co.cont_cuota2_concepto,
               co.cont_neta_1_final,
               co.cont_neta_2,
               co.cont_neta_8,
               co.bam_aplica,
               co.cuota1,
               co.cuota2,
               co.cuota8,
               
               co.cnt_pre_neta as cont_neta_anterior,
               co.cont_neta_1_final as cont_neta_1_simulado,
               co.cont_neta_2 as cont_neta_2_simulado,
               co.cnt_pre_tot_pago as cuota_anterior,
               co.cuota1 as cuota1_simulado,
               co.cuota2 as cuota2_simulado
          from sim_contribuciones2 co
          join simulacion sc on sc.id = co.id_simulacion
          join simulacion sa on sa.id = coalesce(sc.id_simulacion_avaluo, sc.id)
          join eac on eac.eac = sa.eac
          join sim_predio sp 
                on sp.id_simulacion = sa.id and sp.rol = co.rol
               and sp.cod_comuna = l_cod_comuna
               and sp.ano_vigencia_desde < eac.ano
          join predio_eac pe on pe.eac = sa.eac and pe.rol = sp.rol 
          join eac_base e on e.eac_base = pe.eac_base
          left join comuna c on c.cod_comuna = sp.cod_comuna_actual
          left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join destino d on d.cod_destino = sp.cod_destino
         where co.id_simulacion = p_id_simulacion;

        insert into log(texto) values(concat('crea_salida_contrib: insert comuna ', l_cod_comuna, ' (1/2) realizado'));
        commit;

        insert into sal_contribucion(
               id_simulacion_avaluo,
               id_simulacion_contrib,
               simulacion_avaluo,
               simulacion_contrib,
               tiempo,
               rol,
               rol_cnp,
               eac_base,
               tipo,
               cod_comuna,
               comuna,
               cod_direccion_regional,
               direccion_regional,
               cod_ah,
               manzana,
               num_predio,
               cod_destino,
               destino,
               ano_vigencia_desde,
               ano_vigencia_hasta,
               factor_exencion,
               cod_exencion,
               tasa_menor_anterior,
               tasa_mayor_anterior,
               tasa_menor,
               tasa_mayor,
               avaluo_terreno_anterior,
               avaluo_construccion_anterior,
               avaluo_total_anterior,
               avaluo_exento_anterior,
               avaluo_terreno_simulado,
               avaluo_construccion_simulado,
               avaluo_total_simulado,
               avaluo_exento_simulado,
               avaluo_terreno,
               avaluo_construccion,
               avaluo_total,
               avaluo_exento,
               hay_sobretasa,
               cuota_comparacion,
               cuota_base,
               cuota_sin_benef_alza_gradual,
               cont_adicional,
               cont_sobretasa,
               cont_concepto_anterior,
               cont_neta_1,
               cont_neta_2,
               cont_neta_8,
               hay_bam,
               cuota1,
               cuota2,
               cuota8,
               cont_neta_anterior,
               cont_neta_1_simulado,
               cont_neta_2_simulado,
               cuota_anterior,
               cuota1_simulado,
               cuota2_simulado
               )
        select sa.id,
               sc.id,
               concat(sa.origen, lpad(sa.simulacion, 3, '0')),
               concat(sc.origen, lpad(sc.simulacion, 3, '0')),
               'actual' as tiempo,
               sp.rol_actual as rol,
               sp.rol as rol_cnp,
               sp.eac_base,
               pe.tipo,               
               c.cod_comuna,
               c.nombre_comuna as comuna,
               dr.cod_direccion_regional,
               dr.nombre_direccion_regional as direccion_regional,
               sp.cod_ah,
               sp.manzana_actual,
               sp.num_predio_actual,
               sp.cod_destino,
               d.descripcion as destino,
               sp.ano_vigencia_desde,
               sp.ano_vigencia_hasta,
               sp.factor_exencion,
               sp.cod_exencion,
               sp.tasa_menor_anterior,
               sp.tasa_mayor_anterior,
               sp.tasa_menor,
               sp.tasa_mayor,
               e.factor_actualizacion * pe.avaluo_terreno as avaluo_terreno_anterior,
               e.factor_actualizacion * pe.avaluo_construccion as avaluo_construccion_anterior,
               e.factor_actualizacion * pe.avaluo_total_anterior as avaluo_total_anterior,
               -- e.factor_actualizacion * pe.avaluo_exento_anterior as avaluo_exento_anterior,
               coalesce(sp.avaluo_exento_anterior_externo, e.factor_actualizacion * pe.avaluo_exento_anterior) as avaluo_exento_anterior,
               sp.avaluo_lineas_terreno as avaluo_terreno_simulado,
               sp.avaluo_lineas_construccion as avaluo_construccion_simulado,
               sp.avaluo_total as avaluo_total_simulado,
               sp.avaluo_exento as avaluo_exento_simulado,
               e.factor_actualizacion * pe.avaluo_terreno as avaluo_terreno,
               e.factor_actualizacion * pe.avaluo_construccion as avaluo_construccion,
               e.factor_actualizacion * pe.avaluo_total_anterior as avaluo_total,
               -- e.factor_actualizacion * pe.avaluo_exento_anterior as avaluo_exento,
               coalesce(sp.avaluo_exento_anterior_externo, e.factor_actualizacion * pe.avaluo_exento_anterior) as avaluo_exento,
               co.hay_sobretasa,
               co.cnt_pre_cuota_compara, 
               co.cnt_pre_cbase,
               null as cont_sin_benef_alza_gradual,
               co.cnt_pre_adic as cont_adicional,
               co.cnt_pre_sobretasa as cont_sobretasa,
               co.cnt_pre_concepto,
               co.cnt_pre_neta as cont_neta_1,
               co.cnt_pre_neta as cont_neta_2, -- TODO: corregir!
               co.cnt_pre_neta as cont_neta_8, -- TODO: corregir!
               co.bam_aplica,
               co.cnt_pre_tot_pago as cuota1,
               null as cuota2,
               null as cuota8,

               co.cnt_pre_neta as cont_neta_anterior,
               co.cont_neta_1_final as cont_neta_1_simulado,
               co.cont_neta_2 as cont_neta_2_simulado,
               co.cnt_pre_tot_pago as cuota_anterior,
               co.cuota1 as cuota1_simulado,
               co.cuota2 as cuota2_simulado
          from sim_contribuciones2 co
          join simulacion sc on sc.id = co.id_simulacion
          join simulacion sa on sa.id = coalesce(sc.id_simulacion_avaluo, sc.id)
          join eac on eac.eac = sa.eac
          join sim_predio sp 
                on sp.id_simulacion = sa.id and sp.rol = co.rol
               and sp.cod_comuna = l_cod_comuna
               and sp.ano_vigencia_desde < eac.ano
          join predio_eac pe on pe.eac = sa.eac and pe.rol = sp.rol 
          join eac_base e on e.eac_base = pe.eac_base
          left join comuna c on c.cod_comuna = sp.cod_comuna_actual
          left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join destino d on d.cod_destino = sp.cod_destino
         where co.id_simulacion = p_id_simulacion;

        insert into log(texto) values(concat('crea_salida_contrib: insert comuna ', l_cod_comuna, ' (2/2) realizado'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'crea_salida_contrib() finalizado');
    commit;
end;
//

delimiter ;
