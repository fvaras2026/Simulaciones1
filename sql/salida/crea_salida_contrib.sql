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
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado 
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
               avaluo_total_anterior,
               avaluo_exento_anterior,
               avaluo_total,
               avaluo_exento,
               hay_sobretasa,
               cuota_comparacion,
               cuota_base,
               cuota_sin_benef_alza_gradual,
               cont_adicional,
               cont_sobretasa,
               cont_neta_1,
               cont_neta_2,
               cuota1,
               cuota2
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
               e.factor_actualizacion * pe.avaluo_total_anterior as avaluo_total_anterior,
               e.factor_actualizacion * pe.avaluo_exento_anterior as avaluo_exento_anterior,
               sp.avaluo_total,
               sp.avaluo_exento,
               co.hay_sobretasa,
               co.cnt_pre_cuota_compara, 
               co.cnt_pre_cbase,
               co.cont_sin_benef_alza_gradual,
               co.cont_adicional,
               co.cont_sobretasa,
               co.cont_neta_1,
               co.cont_neta_2,
               co.cuota1,
               co.cuota2
          from sim_contribuciones2 co
          join simulacion sc on sc.id = co.id_simulacion
          join simulacion sa on sa.id = sc.id_simulacion_avaluo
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

        insert into log(texto) values(concat('insert comuna ', l_cod_comuna, ' (1/2) realizado'));
        commit;

        /*
        insert into sal_predio(
               id_simulacion,
               simulacion,
               tiempo,
               rol,
               rol_cnp,
               eac_base,
               tipo,
               tiene_bien_comun,
               cod_comuna,
               comuna,
               cod_direccion_regional,
               direccion_regional,
               orden_direccion_regional,
               cod_ah,
               factor_altura,
               cod_excepcion,
               excepcion,
               factor_excepcion,
               manzana,
               num_predio,
               cod_destino,
               destino,
               superficie,
               ano_vigencia_desde,
               ano_vigencia_hasta,
               piso_maximo,
               -- cod_exencion1,
               -- exencion1,
               -- ano_exencion1,
               -- factor_exencion1,
               -- cod_exencion2,
               -- exencion2,
               -- ano_exencion2,
               -- factor_exencion2,
               -- cod_exencion_particular,
               -- factor_exencion_particular,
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
               -- avaluo_afecto_anterior,
               avaluo_afecto_anterior,
               afecto_anterior,
               -- avaluo_exento_comuna_anterior,
               avaluo_exento_comuna_anterior,
               -- avaluo_exento_factor_anterior,
               avaluo_exento_factor_anterior,
               -- avaluo_exento_partes_anterior,
               avaluo_exento_partes_anterior,
               -- avaluo_exento_habita_anterior,
               avaluo_exento_habita_anterior,
               -- avaluo_exento_anterior_ajustado,
               avaluo_exento_anterior_ajustado,
               avaluo_terreno,
               avaluo_construccion,
               avaluo_global,
               factor_avaluo_global,
               avaluo_partes,
               avaluo_bienes_comunes,
               avaluo_total,
               avaluo_exento_comuna,
               avaluo_exento_factor,
               avaluo_exento_partes,
               avaluo_exento_habitacional,
               avaluo_exento,
               avaluo_afecto,
               afecto,
               hay_reavaluo,
               hay_sobretasa,
               cuota_comparacion,
               cuota_base,
               cuota_sin_benef_alza_gradual,
               cuota1,
               cuota2)
        select sp.id_simulacion,
               concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
               'actual' as tiempo,
               sp.rol_actual as rol,
               pe.rol as rol_cnp,
               pe.eac_base,
               pe.tipo,
               pe.tiene_bien_comun,
               c.cod_comuna,
               c.nombre_comuna as comuna,
               dr.cod_direccion_regional,
               dr.nombre_direccion_regional as direccion_regional,
               dr.orden as orden_direccion_regional,
               sp.cod_ah,
               sp.factor_altura,
               sp.cod_excepcion,
               concat(sp.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
               sp.factor_excepcion,
               sp.manzana,
               sp.num_predio,
               sp.cod_destino,
               d.descripcion destino,
               pe.superficie,
               pe.ano_vigencia_desde,
               pe.ano_vigencia_hasta,
               pe.piso_maximo,
               -- pe.cod_exencion1,
               -- e1.descripcion exencion1,
               -- pe.ano_exencion1,
               -- pe.factor_exencion1,
               -- pe.cod_exencion2,
               -- e2.descripcion exencion2,
               -- pe.ano_exencion2,
               -- pe.factor_exencion2,
               -- pe.cod_exencion_particular,
               -- pe.factor_exencion_particular,
               sp.factor_exencion,
               sp.cod_exencion,
               sp.tasa_menor_anterior,
               sp.tasa_mayor_anterior,
               sp.tasa_menor,
               sp.tasa_mayor,
               0 as avaluo_terreno_anterior,
               0 as avaluo_construccion_anterior,
               0 as avaluo_total_anterior,
               0 as avaluo_exento_anterior,
               0 as avaluo_afecto_anterior,
               0 as afecto_anterior,
               0 as avaluo_exento_comuna_anterior,
               0 as avaluo_exento_factor_anterior,
               0 as avaluo_exento_partes_anterior,
               0 as avaluo_exento_habita_anterior,
               0 as avaluo_exento_anterior_ajustado,
               e.factor_actualizacion * pe.avaluo_terreno,
               e.factor_actualizacion * pe.avaluo_construccion,
               e.factor_actualizacion * pe.avaluo_global,
               e.factor_actualizacion * sp.factor_avaluo_global,
               e.factor_actualizacion * sp.avaluo_partes,
               e.factor_actualizacion * sp.avaluo_bienes_comunes,
               e.factor_actualizacion * pe.avaluo_total_anterior as avaluo_total,
               e.factor_actualizacion * sp.avaluo_exento_comuna,
               e.factor_actualizacion * sp.avaluo_exento_factor,
               e.factor_actualizacion * sp.avaluo_exento_partes,
               e.factor_actualizacion * sp.avaluo_exento_habitacional,
               e.factor_actualizacion * pe.avaluo_exento_anterior as avaluo_exento,
               e.factor_actualizacion * (pe.avaluo_total_anterior - pe.avaluo_exento_anterior) as avaluo_afecto,
               case when pe.avaluo_total_anterior > pe.avaluo_exento_anterior then 1 else 0 end as afecto,
               0 as hay_reavaluo,
               0 as hay_sobretasa,
               0 as cuota_comparacion,
               0 as cuota_base,
               0 as cuota_sin_benef_alza_gradual,
               sc.cuota1,
               sc.cuota2
          from sim_predio sp
          join simulacion s on s.id = sp.id_simulacion
          join eac on eac.eac = s.eac
          join predio_eac pe on pe.eac = s.eac and pe.rol = sp.rol 
          join eac_base e on e.eac_base = pe.eac_base
          left join comuna c on c.cod_comuna = sp.cod_comuna_actual
          left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join destino d on d.cod_destino = sp.cod_destino
          left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
          left join sim_contribuciones2 sc on sc.id_simulacion = p_id_simulacion and sc.rol = sp.rol 
          -- left join exencion e1 on e1.cod_exencion = pe.cod_exencion1
          -- left join exencion e2 on e2.cod_exencion = pe.cod_exencion2
         where sp.id_simulacion = p_id_simulacion
           and sp.cod_comuna = l_cod_comuna
           and sp.ano_vigencia_desde < eac.ano;
        */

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
               avaluo_total_anterior,
               avaluo_exento_anterior,
               avaluo_total,
               avaluo_exento,
               hay_sobretasa,
               cuota_comparacion,
               cuota_base,
               cuota_sin_benef_alza_gradual,
               cont_adicional,
               cont_sobretasa,
               cont_neta_1,
               cont_neta_2,
               cuota1,
               cuota2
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
               0 as avaluo_total_anterior,
               0 as avaluo_exento_anterior,
               e.factor_actualizacion * pe.avaluo_total_anterior as avaluo_total,
               e.factor_actualizacion * pe.avaluo_exento_anterior as avaluo_exento,
               co.hay_sobretasa,
               0 as cnt_pre_cuota_compara, 
               0 as cnt_pre_cbase,
               0 as cont_sin_benef_alza_gradual,
               0 as cont_adicional,
               0 as cont_sobretasa,
               0 as cont_neta_1,
               0 as cont_neta_2,
               co.cuota1,
               co.cuota2
          from sim_contribuciones2 co
          join simulacion sc on sc.id = co.id_simulacion
          join simulacion sa on sa.id = sc.id_simulacion_avaluo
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

        insert into log(texto) values(concat('insert comuna ', l_cod_comuna, ' (2/2) realizado'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'crea_salida_contrib() finalizado');
    commit;
end;
//

delimiter ;
