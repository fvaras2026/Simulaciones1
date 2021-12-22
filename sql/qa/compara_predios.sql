delimiter ;
drop procedure if exists compara_predios;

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
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into sim_predio_comp(
            id_simulacion_1,
            id_simulacion_2,
            rol,
            rol_actual,
            tipo,
            cod_comuna,
            cod_comuna_actual,
            avaluo_1,
            avaluo_2,
            avaluo_exento_1,
            avaluo_exento_2,
            
            cuota_comparacion_1,
            cuota_comparacion_2,
            cuota_base_1,
            cuota_base_2,
            cuota_sin_benef_alza_gradual_1,
            cuota_sin_benef_alza_gradual_2,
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
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento,
            p2.avaluo_exento,

            p1.cuota_comparacion,
            p2.cuota_comparacion,
            p1.cuota_base,
            p2.cuota_base,
            p1.cuota_sin_benef_alza_gradual,
            p2.cuota_sin_benef_alza_gradual,
            c1.cuota1,
            c2.cuota1,
            c1.cuota2,
            c2.cuota2,

            case when count(l.rol) > 0 then 0 else 1 end
            
          from sim_predio p1
          join sim_contribuciones2 c1
                on c1.id_simulacion = p_id_simulacion_1
               and c1.rol = p1.rol
          join sim_predio p2
                on p2.id_simulacion = p_id_simulacion_2
               and p2.rol = p1.rol
          join sim_contribuciones2 c2
                on c2.id_simulacion = p_id_simulacion_2
               and c2.rol = p1.rol
          left join sim_linea_comp l
                on l.id_simulacion_1 = p_id_simulacion_1
               and l.id_simulacion_2 = p_id_simulacion_2
               and l.rol = p1.rol
               and l.factores_iguales = 0
         where p1.id_simulacion = p_id_simulacion_1
           and p1.cod_comuna = l_cod_comuna
           and p1.ano_vigencia_desde < 2022 -- eac.ano
           and p1.tipo not in ('BC', 'PA')
         group by 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p1.rol,
            p1.rol_actual,
            p1.tipo,
            p1.cod_comuna,
            p1.cod_comuna_actual,
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento,
            p2.avaluo_exento,
            p1.cuota_comparacion,
            p2.cuota_comparacion,
            p1.cuota_base,
            p2.cuota_base,
            p1.cuota_sin_benef_alza_gradual,
            p2.cuota_sin_benef_alza_gradual,
            c1.cuota1,
            c2.cuota1,
            c1.cuota2,
            c2.cuota2
               ;

        insert into log(texto) values(concat('compara_predios() comuna ', l_cod_comuna, ' finalizado'));
        commit;

        update sim_predio_comp
           set situacion_avaluo = 'iguales'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and avaluo_1 = avaluo_2;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and avaluo_exento_1 = avaluo_exento_2;

        commit;

        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.0001'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.0001;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.0001'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.0001;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.01'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.01;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.01'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.01;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo = 'iguales 0.1'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and situacion_avaluo = '-'
           and dif_porc_avaluo < 0.1;

        commit;
        
        update sim_predio_comp
           set situacion_avaluo_exento = 'iguales 0.1'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and situacion_avaluo_exento = '-'
           and dif_porc_avaluo_exento < 0.1;

        commit;

        update sim_predio_comp
           set situacion_avaluo = 'avaluo afecto igual'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = l_cod_comuna
           and situacion_avaluo = '-'
           and avaluo_1 - avaluo_exento_1 = avaluo_2 - avaluo_exento_2;

        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion_1, 'compara_predios() finalizado');
    commit;
end;
//

delimiter ;
