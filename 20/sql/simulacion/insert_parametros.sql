use avaluo20;

delimiter ;
drop procedure if exists insert_parametros;

delimiter //
create 
-- definer = jnavarro
procedure insert_parametros(
    p_id_simulacion int
) modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, '0', 'insert_parametros') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros');

    -- replicacion entradas

    insert into area_homogenea(
           id_simulacion,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf)
    select p_id_simulacion,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf
      from area_homogenea
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla area_homogenea iniciada');
    commit;

    insert into beneficio_adulto_mayor(
           id_simulacion,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa)
    select p_id_simulacion,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa
      from beneficio_adulto_mayor
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla beneficio_adulto_mayor iniciada');
    commit;

    insert into brsimsobretasa(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from brsimsobretasa
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla brsimsobretasa iniciada');
    commit;

    insert into brtmpnosne(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from brtmpnosne
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla brtmpnosne iniciada');
    commit;

    insert into grupo_comunal(
           id_simulacion,
           cod_grupo_comunal,
           factor)
    select p_id_simulacion,
           cod_grupo_comunal,
           factor
      from grupo_comunal
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla grupo_comunal iniciada');
    commit;

    insert into comuna_grupo_comunal(
           id_simulacion,
           cod_grupo_comunal,
           cod_comuna)
    select p_id_simulacion,
           cod_grupo_comunal,
           cod_comuna
      from comuna_grupo_comunal
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla comuna_grupo_comunal iniciada');
    commit;

    insert into clase(
           id_simulacion,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion)
    select p_id_simulacion,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion
      from clase
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla clase iniciada');
    commit;

    insert into calidad(
           id_simulacion,
           cod_clase,
           calidad,
           valor_uf,
           descripcion)
    select p_id_simulacion,
           cod_clase,
           calidad,
           valor_uf,
           descripcion
      from calidad
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla calidad iniciada');
    commit;

    insert into mapeo_clase_calidad(
           id_simulacion_origen,
           cod_clase_origen,
           calidad_origen,
           id_simulacion,
           cod_clase,
           calidad)
    select id_simulacion_origen,
           cod_clase_origen,
           calidad_origen,
           p_id_simulacion,
           cod_clase,
           calidad
      from mapeo_clase_calidad
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla mapeo_clase_calidad iniciada');
    commit;

    insert into calidad_linea(
           id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad)
    select p_id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad
      from calidad_linea
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla calidad_linea iniciada');
    commit;

    insert into datos_linea_terreno(
           id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select p_id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno
      from datos_linea_terreno
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla datos_linea_terreno iniciada');
    commit;

    insert into dfl2(
           id_simulacion,
           rol,
           fraccion_dfl2)
    select p_id_simulacion,
           rol,
           fraccion_dfl2
      from dfl2
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla dfl2 iniciada');
    commit;

    insert into exencion_predio(
           id_simulacion,
           rol,
           cod_exencion,
           factor_exencion)
    select p_id_simulacion,
           rol,
           cod_exencion,
           factor_exencion
      from exencion_predio
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla exencion_predio iniciada');
    commit;

    insert into factor_altura(
           id_simulacion,
           cod_comuna,
           cod_ah,
           -- cod_ubicacion,
           piso_desde,
           piso_hasta,
           factor)
    select p_id_simulacion,
           cod_comuna,
           cod_ah,
           -- cod_ubicacion,
           piso_desde,
           piso_hasta,
           factor
      from factor_altura
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_altura iniciada');
    commit;

    insert into factor_avaluo_global(
           id_simulacion,
           eac_origen,
           factor)
    select p_id_simulacion,
           eac_origen,
           factor
      from factor_avaluo_global
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_avaluo_global iniciada');
    commit;

    insert into factor_comercial(
           id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector)
    select p_id_simulacion,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector
      from factor_comercial
     where id_simulacion = -1;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_comercial iniciada');
    commit;

    insert into factor_frente_fondo(
           id_simulacion,
           inicio_cuo,
           fin_cuo,
           factor)
    select p_id_simulacion,
           inicio_cuo,
           fin_cuo,
           factor
      from factor_frente_fondo
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_frente_fondo iniciada');
    commit;

    insert into factor_superficie(
           id_simulacion,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor)
    select p_id_simulacion,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor
      from factor_superficie
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla factor_superficie iniciada');
    commit;

    insert into piso_comuna(
           id_simulacion,
           cod_comuna,
           piso)
    select p_id_simulacion,
           cod_comuna,
           piso
      from piso_comuna
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla piso_comuna iniciada');
    commit;

    insert into tasa_comuna(
           id_simulacion,
           cod_comuna,
           tasa)
    select p_id_simulacion,
           cod_comuna,
           tasa
      from tasa_comuna
     where id_simulacion = -1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'tabla tasa_comuna iniciada');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'parametros insertados');
    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros');
    commit;
end;
//

delimiter ;
