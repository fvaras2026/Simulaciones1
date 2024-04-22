delimiter ;
drop procedure if exists reavaluo.crea_salida_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure reavaluo.crea_salida_lineas(
    p_id_simulacion int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from reavaluo.comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    truncate table reavaluo.sal_linea;

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into reavaluo.sal_linea(
               id_simulacion,
               simulacion,
               tiempo,
               rol,
               rol_cnp,

               tipo,
               num_linea,
               ano_construccion,
               cod_comuna,
               comuna,
               cod_direccion_regional,
               direccion_regional,
               cod_ah,
               superficie_maxima_ah,
               cod_destino_predio,
               destino_predio,
               cod_destino,
               destino,
               cod_clase,
               clase,
               calidad,
               superficie,
               numero_piso,
               frente,
               fondo,

               factor_frente_fondo,
               factor_superficie,
               cod_excepcion,
               factor_excepcion,
               factor_altura,
               factor_comuna_ah,
               factor_guia_terreno,
               factor_terreno,

               -- factores lineas construccion
               factor_depreciacion,
               factor_guia_comercial,
               factor_corrector_comercial,
               factor_comunal,
               factor_otros,
               cod_condicion,
               factor_condicion,

               valor_unitario,
               avaluo_anterior,
               avaluo)

        select sp.id_simulacion,
               concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
               'simulado' as tiempo,
               sp.rol_actual as rol,
               sp.rol as rol_cnp,

               sl.tipo,
               sl.num_linea,
               sl.ano_construccion,
               sl.cod_comuna,
               c.nombre_comuna as comuna,
               dr.cod_direccion_regional,
               dr.nombre_direccion_regional as direccion_regional,
               sl.cod_ah,
               ah.superficie_maxima,
               sp.cod_destino as cod_destino_predio,
               dp.descripcion as destino_predio,
               sl.cod_destino as cod_destino_linea,
               dl.descripcion as destino_linea,
               sl.cod_clase,
               cl.descripcion as clase,
               sl.calidad,
               sl.superficie,
               sl.numero_piso,
               sl.frente,
               sl.fondo,
               
               sl.factor_frente_fondo,
               sl.factor_superficie,
               sl.cod_excepcion,
               sl.factor_excepcion,
               sl.factor_altura,
               sl.factor_comuna_ah,
               sl.factor_guia_terreno,
               sl.factor_terreno,

               -- factores lineas construccion
               sl.factor_depreciacion,
               sl.factor_guia_comercial,
               sl.factor_corrector_comercial,
               sl.factor_comunal,
               sl.factor_otros,
               sl.cod_condicion,
               sl.factor_condicion,

               sl.valor_unitario,
               e.factor_actualizacion * l.avaluo as avaluo_anterior,
               sl.avaluo
               
          from reavaluo.sim_predio sp
          join reavaluo.simulacion s on s.id = p_id_simulacion
          join reavaluo.eac on eac.eac = s.eac
          join reavaluo.sim_linea sl on sl.id_simulacion = p_id_simulacion and sl.rol = sp.rol
          left join reavaluo.linea l on l.eac = eac.eac and l.rol = sl.rol and l.tipo = sl.tipo and l.num_linea = sl.num_linea
          left join reavaluo.eac_base e on e.eac_base = l.eac_base
          left join reavaluo.comuna c on c.cod_comuna = l_cod_comuna
          left join reavaluo.direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join reavaluo.area_homogenea ah on ah.id_simulacion = p_id_simulacion and ah.cod_comuna = l_cod_comuna and ah.cod_ah = sl.cod_ah
          left join reavaluo.destino dp on dp.cod_destino = sp.cod_destino
          left join reavaluo.destino dl on dl.cod_destino = sl.cod_destino
          left join reavaluo.clase cl on cl.id_simulacion = p_id_simulacion and cl.cod_clase = sl.cod_clase

         where sp.id_simulacion = p_id_simulacion
           and sp.cod_comuna = l_cod_comuna
           and sp.ano_vigencia_desde < eac.ano;

        insert into reavaluo.log(texto) values(concat('insert comuna ', l_cod_comuna, ' (1/2) realizado'));
        commit;

        insert into reavaluo.sal_linea(
               id_simulacion,
               simulacion,
               tiempo,
               rol,
               rol_cnp,

               tipo,
               num_linea,
               ano_construccion,
               cod_comuna,
               comuna,
               cod_direccion_regional,
               direccion_regional,
               cod_ah,
               superficie_maxima_ah,
               cod_destino_predio,
               destino_predio,
               cod_destino,
               destino,
               cod_clase,
               clase,
               calidad,
               superficie,
               numero_piso,
               frente,
               fondo,

               factor_frente_fondo,
               factor_superficie,
               cod_excepcion,
               factor_excepcion,
               factor_altura,
               factor_comuna_ah,
               factor_guia_terreno,
               factor_terreno,

               -- factores lineas construccion
               factor_depreciacion,
               factor_guia_comercial,
               factor_corrector_comercial,
               factor_comunal,
               factor_otros,
               cod_condicion,
               factor_condicion,

               valor_unitario,
               avaluo_anterior,
               avaluo)

        select sp.id_simulacion,
               concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
               'actual' as tiempo,
               sp.rol_actual as rol,
               sp.rol as rol_cnp,

               sl.tipo,
               sl.num_linea,
               sl.ano_construccion,
               sl.cod_comuna,
               c.nombre_comuna as comuna,
               dr.cod_direccion_regional,
               dr.nombre_direccion_regional as direccion_regional,
               sl.cod_ah,
               ah.superficie_maxima,
               sp.cod_destino as cod_destino_predio,
               dp.descripcion as destino_predio,
               sl.cod_destino as cod_destino_linea,
               dl.descripcion as destino_linea,
               sl.cod_clase,
               cl.descripcion as clase,
               sl.calidad,
               sl.superficie,
               sl.numero_piso,
               sl.frente,
               sl.fondo,
               
               0 as factor_frente_fondo,
               0 as factor_superficie,
               '-' as cod_excepcion,
               0 as factor_excepcion,
               0 as factor_altura,
               0 as factor_comuna_ah,
               0 as factor_guia_terreno,
               0 as factor_terreno,

               -- factores lineas construccion
               0 as factor_depreciacion,
               0 as factor_guia_comercial,
               0 as factor_corrector_comercial,
               0 as factor_comunal,
               0 as factor_otros,
               '-' as cod_condicion,
               0 as factor_condicion,

               0 as valor_unitario,
               0 as avaluo_anterior,
               e.factor_actualizacion * l.avaluo as avaluo

          from reavaluo.sim_predio sp
          join reavaluo.simulacion s on s.id = p_id_simulacion
          join reavaluo.eac on eac.eac = s.eac
          join reavaluo.sim_linea sl on sl.id_simulacion = p_id_simulacion and sl.rol = sp.rol
          left join reavaluo.linea l on l.eac = eac.eac and l.rol = sl.rol and l.tipo = sl.tipo and l.num_linea = sl.num_linea
          left join reavaluo.eac_base e on e.eac_base = l.eac_base

          left join reavaluo.comuna c on c.cod_comuna = l_cod_comuna
          left join reavaluo.direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
          left join reavaluo.area_homogenea ah on ah.id_simulacion = p_id_simulacion and l_cod_comuna = ah.cod_comuna and ah.cod_ah = sl.cod_ah
          left join reavaluo.destino dp on dp.cod_destino = sp.cod_destino
          left join reavaluo.destino dl on dl.cod_destino = sl.cod_destino
          left join reavaluo.clase cl on cl.id_simulacion = p_id_simulacion and cl.cod_clase = sl.cod_clase
          
         where sp.id_simulacion = p_id_simulacion
           and sp.cod_comuna = l_cod_comuna
           and sp.ano_vigencia_desde < eac.ano;

        insert into reavaluo.log(texto) values(concat('insert comuna ', l_cod_comuna, ' (2/2) realizado'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into reavaluo.log(id_simulacion, texto) values(p_id_simulacion, 'crea_salida_lineas() finalizado');
    commit;
end;
//

delimiter ;
