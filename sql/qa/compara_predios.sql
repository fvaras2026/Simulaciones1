delimiter ;
drop procedure if exists compara_predios;
drop procedure if exists compara_predios_2;
drop procedure if exists compara_predios_comuna;
drop procedure if exists compara_predios_comuna_2;

delimiter //
create 
-- definer = jnavarro 
procedure compara_predios(
    p_id_simulacion_1 int,
    p_id_simulacion_2 int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select c.cod_comuna
       from comuna c
      where not exists(
                select 1
                  from sim_predio_comp p
                 where p.id_simulacion_1 = p_id_simulacion_1
                   and p.id_simulacion_2 = p_id_simulacion_2
                   and p.cod_comuna = c.cod_comuna
            ) 
      order by c.cod_comuna;
    declare continue handler for not found set l_done = true;

    truncate table sim_predio_comp;

    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

		call compara_predios_comuna(p_id_simulacion_1, p_id_simulacion_2, l_cod_comuna);
    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion_1, 'compara_predios() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure compara_predios_2(
    p_id_simulacion_1 int,
    p_id_simulacion_2 int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select c.cod_comuna
       from comuna c
      where not exists(
                select 1
                  from sim_predio_comp p
                 where p.id_simulacion_1 = p_id_simulacion_1
                   and p.id_simulacion_2 = p_id_simulacion_2
                   and p.cod_comuna = c.cod_comuna
            ) 
      order by c.cod_comuna;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

		call compara_predios_comuna_2(p_id_simulacion_1, p_id_simulacion_2, l_cod_comuna);
    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion_1, 'compara_predios() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure compara_predios_comuna(
    p_id_simulacion_1 int,
    p_id_simulacion_2 int,
    p_cod_comuna varchar(5)
) modifies sql data
begin
        insert into sim_predio_comp(
            id_simulacion_1,
            id_simulacion_2,
            rol,
            rol_actual,
            tipo,
            cod_comuna,
            cod_comuna_actual,
            cod_destino,

            tasa_menor_vigente,
            tasa_mayor_vigente,
            tasa_menor,
            tasa_mayor,
            avaluo_cambio_tasa_vigente,
            avaluo_cambio_tasa,
            factor_actualizacion,
            avaluo_vigente_1,
            avaluo_vigente_2,
            avaluo_1,
            avaluo_2,
            avaluo_exento_vigente_1,
            avaluo_exento_vigente_2,
            avaluo_exento_1,
            avaluo_exento_2,
           
            cont_adicional_1,
            cont_adicional_2,
            aplica_sobretasa,
            cont_sobretasa_1,
            cont_sobretasa_2,
            cont_neta_bam_1,
            cont_neta_bam_2,
            cont_adicional_bam_1,
            cont_adicional_bam_2,
            cont_sobretasa_bam_1,
            cont_sobretasa_bam_2,
            
            cuota_comparacion_1,
            cuota_comparacion_2,
            cuota_base_1,
            cuota_base_2,
            cuota_sin_benef_alza_gradual_1,
            cuota_sin_benef_alza_gradual_2,
            cuota_neta_1,
            cuota_neta_2,
            cuota1_1,
            cuota1_2,
            cuota2_1,
            cuota2_2,

            factores_iguales)

        select 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p1.rol,
            p1.rol_actual,
            p1.tipo,
            p1.cod_comuna,
            p1.cod_comuna_actual,
            p1.cod_destino,

            p1.tasa_menor_anterior,
            p1.tasa_mayor_anterior,
            p1.tasa_menor,
            p1.tasa_mayor,
            s.avaluo_cambio_tasa_anterior,
            s.avaluo_cambio_tasa,
            e.factor_actualizacion,
            p1.avaluo_total_anterior,
            p2.avaluo_total_anterior,
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento_anterior_ajustado,
            p2.avaluo_exento_anterior_ajustado,
            p1.avaluo_exento,
            p2.avaluo_exento,

            c1.cont_adicional,
            c2.cont_adicional,
            p1.hay_sobretasa,
            c1.cont_sobretasa,
            c2.cont_sobretasa,
            c1.cont_neta_bam,
            c2.cont_neta_bam,
            c1.cont_adicional_bam,
            c2.cont_adicional_bam,
            c1.cont_sobretasa_bam,
            c2.cont_sobretasa_bam,
            
            coalesce(p1.cuota_comparacion, c1.cnt_pre_cuota_compara),
            coalesce(p2.cuota_comparacion, c2.cnt_pre_cuota_compara),
            coalesce(p1.cuota_base, c1.cnt_pre_cbase),
            coalesce(p2.cuota_base, c2.cnt_pre_cbase),
            coalesce(p1.cuota_sin_benef_alza_gradual, c1.cont_sin_benef_alza_gradual),
            coalesce(p2.cuota_sin_benef_alza_gradual, c2.cont_sin_benef_alza_gradual),
            c1.cont_neta_1,
            c2.cont_neta_1,
            c1.cuota1,
            c2.cuota1,
            c1.cuota2,
            c2.cuota2,

            case when count(l.rol) > 0 then 0 else 1 end
            
          from sim_predio p1
          join simulacion s
                on s.id = p1.id_simulacion
          join eac_base e
                on e.eac = s.eac
               and e.eac_base = p1.eac_base
          left join sim_contribuciones2 c1
                on c1.id_simulacion = p_id_simulacion_1
               and c1.rol = p1.rol
          join sim_predio p2
                on p2.id_simulacion = p_id_simulacion_2
               and p2.rol = p1.rol
          left join sim_contribuciones2 c2
                on c2.id_simulacion = p_id_simulacion_2
               and c2.rol = p1.rol
          left join sim_linea_comp l
                on l.id_simulacion_1 = p_id_simulacion_1
               and l.id_simulacion_2 = p_id_simulacion_2
               and l.rol = p1.rol
               and l.factores_iguales = 0
         where p1.id_simulacion = p_id_simulacion_1
           and p1.cod_comuna = p_cod_comuna
           and p1.ano_vigencia_desde < 2022 -- eac.ano
           -- and p1.tipo not in ('BC', 'PA')
         group by 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p1.rol,
            p1.rol_actual,
            p1.tipo,
            p1.cod_comuna,
            p1.cod_comuna_actual,
            p1.cod_destino,

            p1.tasa_menor_anterior,
            p1.tasa_mayor_anterior,
            p1.tasa_menor,
            p1.tasa_mayor,
            s.avaluo_cambio_tasa_anterior,
            s.avaluo_cambio_tasa,
            e.factor_actualizacion,
            p1.avaluo_total_anterior,
            p2.avaluo_total_anterior,
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento_anterior_ajustado,
            p2.avaluo_exento_anterior_ajustado,
            p1.avaluo_exento,
            p2.avaluo_exento,

            c1.cont_adicional,
            c2.cont_adicional,
            p1.hay_sobretasa,
            c1.cont_sobretasa,
            c2.cont_sobretasa,
            c1.cont_neta_bam,
            c2.cont_neta_bam,
            c1.cont_adicional_bam,
            c2.cont_adicional_bam,
            c1.cont_sobretasa_bam,
            c2.cont_sobretasa_bam,
            coalesce(p1.cuota_comparacion, c1.cnt_pre_cuota_compara),
            coalesce(p2.cuota_comparacion, c2.cnt_pre_cuota_compara),
            coalesce(p1.cuota_base, c1.cnt_pre_cbase),
            coalesce(p2.cuota_base, c2.cnt_pre_cbase),
            coalesce(p1.cuota_sin_benef_alza_gradual, c1.cont_sin_benef_alza_gradual),
            coalesce(p2.cuota_sin_benef_alza_gradual, c2.cont_sin_benef_alza_gradual),
            c1.cont_neta_1,
            c2.cont_neta_1,
            c1.cuota1,
            c2.cuota1,
            c1.cuota2,
            c2.cuota2;

        update sim_predio_comp
           set situacion_avaluo = 'iguales'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and avaluo_1 = avaluo_2;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and avaluo_exento_1 = avaluo_exento_2;

        commit;

        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.0001'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.0001;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.0001'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.0001;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.01'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.01;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.01'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.01;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.1'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.1;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.1'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.1;

        commit;

        update sim_predio_comp
           set situacion_avaluo = 'avaluo afecto igual'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and avaluo_1 - avaluo_exento_1 = avaluo_2 - avaluo_exento_2;

        commit;

        insert into log(texto) values(concat('compara_predios() comuna ', p_cod_comuna, ' finalizado'));
        commit;
end;
//

create 
-- definer = jnavarro 
procedure compara_predios_comuna_2(
    p_id_simulacion_1 int,
    p_id_simulacion_2 int,
    p_cod_comuna varchar(5)
) modifies sql data
begin
        insert into sim_predio_comp(
            id_simulacion_1,
            id_simulacion_2,
            rol,
            rol_actual,
            tipo,
            cod_comuna,
            cod_comuna_actual,
            cod_destino,

            tasa_menor_vigente,
            tasa_mayor_vigente,
            tasa_menor,
            tasa_mayor,
            avaluo_cambio_tasa_vigente,
            avaluo_cambio_tasa,
            factor_actualizacion,
            avaluo_vigente_1,
            avaluo_vigente_2,
            avaluo_1,
            avaluo_2,
            avaluo_exento_vigente_1,
            avaluo_exento_vigente_2,
            avaluo_exento_1,
            avaluo_exento_2,
           
            factores_iguales)

        select 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p1.rol,
            p1.rol_actual,
            p1.tipo,
            p1.cod_comuna,
            p1.cod_comuna_actual,
            p1.cod_destino,

            p1.tasa_menor_anterior,
            p1.tasa_mayor_anterior,
            p1.tasa_menor,
            p1.tasa_mayor,
            s.avaluo_cambio_tasa_anterior,
            s.avaluo_cambio_tasa,
            e.factor_actualizacion,
            p1.avaluo_total_anterior,
            p2.avaluo_total_anterior,
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento_anterior_ajustado,
            p2.avaluo_exento_anterior_ajustado,
            p1.avaluo_exento,
            p2.avaluo_exento,

            case when count(l.rol) > 0 then 0 else 1 end
            
          from sim_predio p1
          join simulacion s
                on s.id = p1.id_simulacion
          join eac_base e
                on e.eac = s.eac
               and e.eac_base = p1.eac_base
          join sim_predio p2
                on p2.id_simulacion = p_id_simulacion_2
               and p2.rol = p1.rol
          left join sim_linea_comp l
                on l.id_simulacion_1 = p_id_simulacion_1
               and l.id_simulacion_2 = p_id_simulacion_2
               and l.rol = p1.rol
               and l.factores_iguales = 0
         where p1.id_simulacion = p_id_simulacion_1
           and p1.cod_comuna = p_cod_comuna
           and p1.ano_vigencia_desde < 2022 -- eac.ano
           -- and p1.tipo not in ('BC', 'PA')
         group by 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p1.rol,
            p1.rol_actual,
            p1.tipo,
            p1.cod_comuna,
            p1.cod_comuna_actual,
            p1.cod_destino,

            p1.tasa_menor_anterior,
            p1.tasa_mayor_anterior,
            p1.tasa_menor,
            p1.tasa_mayor,
            s.avaluo_cambio_tasa_anterior,
            s.avaluo_cambio_tasa,
            e.factor_actualizacion,
            p1.avaluo_total_anterior,
            p2.avaluo_total_anterior,
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento_anterior_ajustado,
            p2.avaluo_exento_anterior_ajustado,
            p1.avaluo_exento,
            p2.avaluo_exento;

        update sim_predio_comp
           set situacion_avaluo = 'iguales'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and avaluo_1 = avaluo_2;

        commit;
        
        /*
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and avaluo_exento_1 = avaluo_exento_2;

        commit; */

        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.0001'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.0001;

        commit;
        
        /*
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.0001'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.0001;

        commit; */
        
        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.01'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.01;

        commit;
        
        /*
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.01'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.01;

        commit; */
        
        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.1'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.1;

        commit;
        
        /*
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.1'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.1;

        commit;

        update sim_predio_comp
           set situacion_avaluo = 'avaluo afecto igual'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and situacion_avaluo = '-'
           and avaluo_1 - avaluo_exento_1 = avaluo_2 - avaluo_exento_2;
           */

        commit;

        insert into log(texto) values(concat('compara_predios() comuna ', p_cod_comuna, ' finalizado'));
        commit;
end;
//

delimiter ;
