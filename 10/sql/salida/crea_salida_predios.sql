delimiter ;
drop procedure if exists reavaluo.crea_salida_predios;

delimiter //
create 
-- definer = jnavarro 
procedure reavaluo.crea_salida_predios(
    p_id_simulacion int,
    p_do_truncate int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from reavaluo.comuna
      /* where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado */
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    -- defaults:
    set p_do_truncate = coalesce(p_do_truncate, 0);
    
    if p_do_truncate = 1 then
        truncate table reavaluo.sal_predio;
    end if;

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into reavaluo.sal_predio(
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
               rol_bc,
               factor_prorrateo_bc,
               avaluo_bc,
               avaluo_bc_prorrateado,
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
               avaluo_afecto_anterior,
               afecto_anterior,
               avaluo_exento_comuna_anterior,
               avaluo_exento_factor_anterior,
               avaluo_exento_partes_anterior,
               avaluo_exento_habita_anterior,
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
               'simulado' as tiempo,
               sp.rol_actual as rol,
               sp.rol as rol_cnp,
               sp.eac_base,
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
               sp.manzana_actual,
               sp.num_predio_actual,
               sp.cod_destino,
               d.descripcion destino,
               sp.superficie,
               sp.ano_vigencia_desde,
               sp.ano_vigencia_hasta,
               sp.piso_maximo,
               sp.rol_bc,
               sp.factor_prorrateo_bc,
               sp.avaluo_bc,
               sp.avaluo_bc_prorrateado,
               -- sp.cod_exencion1,
               -- e1.descripcion exencion1,
               -- sp.ano_exencion1,
               -- sp.factor_exencion1,
               -- sp.cod_exencion2,
               -- e2.descripcion exencion2,
               -- sp.ano_exencion2,
               -- sp.factor_exencion2,
               -- sp.cod_exencion_particular,
               -- sp.factor_exencion_particular,
               sp.factor_exencion,
               sp.cod_exencion,
               sp.tasa_menor_anterior,
               sp.tasa_mayor_anterior,
               sp.tasa_menor,
               sp.tasa_mayor,
               e.factor_actualizacion * pe.avaluo_terreno as avaluo_terreno_anterior,
               e.factor_actualizacion * pe.avaluo_construccion as avaluo_construccion_anterior,
               e.factor_actualizacion * pe.avaluo_total_anterior as avaluo_total_anterior,
               e.factor_actualizacion * pe.avaluo_exento_anterior as avaluo_exento_anterior,
               -- sp.avaluo_total_anterior - sp.avaluo_exento_anterior_ajustado as avaluo_afecto_anterior,
               e.factor_actualizacion * (pe.avaluo_total_anterior - pe.avaluo_exento_anterior) as avaluo_afecto_anterior,
               case when pe.avaluo_total_anterior > pe.avaluo_exento_anterior then 1 else 0 end as afecto_anterior,
               0 as avaluo_exento_comuna_anterior,
               0 as avaluo_exento_factor_anterior,
               0 as avaluo_exento_partes_anterior,
               0 as avaluo_exento_habita_anterior,
               0 as avaluo_exento_anterior_ajustado,
               sp.avaluo_lineas_terreno as avaluo_terreno,
               sp.avaluo_lineas_construccion as avaluo_construccion,
               sp.avaluo_global,
               sp.factor_avaluo_global,
               sp.avaluo_partes,
               sp.avaluo_bienes_comunes,
               sp.avaluo_total,
               sp.avaluo_exento_comuna,
               sp.avaluo_exento_factor,
               sp.avaluo_exento_partes,
               sp.avaluo_exento_habitacional,
               sp.avaluo_exento,
               sp.avaluo_afecto,
               sp.afecto,
               sp.hay_reavaluo,
               sp.hay_sobretasa,
               sp.cuota_comparacion,
               sp.cuota_base,
               sp.cuota_sin_benef_alza_gradual,
               sc.cuota1,
               sc.cuota2
          from reavaluo.sim_predio sp
          join reavaluo.simulacion s on s.id = sp.id_simulacion
          join reavaluo.eac on eac.eac = s.eac
          join reavaluo.predio_eac pe on pe.eac = s.eac and pe.rol = sp.rol 
          join reavaluo.eac_base e on e.eac_base = pe.eac_base
          left join reavaluo.comuna c on c.cod_comuna = sp.cod_comuna_actual
          left join reavaluo.direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join reavaluo.destino d on d.cod_destino = sp.cod_destino
          left join reavaluo.caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
          left join reavaluo.sim_contribuciones2 sc on sc.id_simulacion = p_id_simulacion and sc.rol = sp.rol 
          -- left join exencion e1 on e1.cod_exencion = sp.cod_exencion1
          -- left join exencion e2 on e2.cod_exencion = sp.cod_exencion2
         where sp.id_simulacion = p_id_simulacion
           and sp.cod_comuna = l_cod_comuna
           and sp.ano_vigencia_desde < eac.ano;

        insert into reavaluo.log(texto) values(concat('insert comuna ', l_cod_comuna, ' (1/2) realizado'));
        commit;

        insert into reavaluo.sal_predio(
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
               e.factor_actualizacion * sp.factor_avaluo_global, -- TODO: revisar si esta bien multiplicar el factor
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
          from reavaluo.sim_predio sp
          join reavaluo.simulacion s on s.id = sp.id_simulacion
          join reavaluo.eac on eac.eac = s.eac
          join reavaluo.predio_eac pe on pe.eac = s.eac and pe.rol = sp.rol 
          join reavaluo.eac_base e on e.eac_base = pe.eac_base
          left join reavaluo.comuna c on c.cod_comuna = sp.cod_comuna_actual
          left join reavaluo.direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join reavaluo.destino d on d.cod_destino = sp.cod_destino
          left join reavaluo.caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
          left join reavaluo.sim_contribuciones2 sc on sc.id_simulacion = p_id_simulacion and sc.rol = sp.rol 
          -- left join exencion e1 on e1.cod_exencion = pe.cod_exencion1
          -- left join exencion e2 on e2.cod_exencion = pe.cod_exencion2
         where sp.id_simulacion = p_id_simulacion
           and sp.cod_comuna = l_cod_comuna
           and sp.ano_vigencia_desde < eac.ano;

        insert into reavaluo.log(texto) values(concat('insert comuna ', l_cod_comuna, ' (2/2) realizado'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'crea_salida_predios() finalizado');
    commit;
end;
//

delimiter ;
