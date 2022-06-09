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

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert area_homogenea');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert area_homogenea');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert beneficio_adulto_mayor');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert beneficio_adulto_mayor');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert brsimsobretasa');

    insert into brsimsobretasa(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from brsimsobretasa
     where id_simulacion = -1;

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert brsimsobretasa');
    
    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert brtmpnosne');

    insert into brtmpnosne(
           id_simulacion,
           rol)
    select p_id_simulacion,
           rol
      from brtmpnosne
     where id_simulacion = -1;

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert brtmpnosne');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert grupo_comunal');

    insert into grupo_comunal(
           id_simulacion,
           cod_grupo_comunal,
           factor)
    select p_id_simulacion,
           cod_grupo_comunal,
           factor
      from grupo_comunal
     where id_simulacion = -1;

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert grupo_comunal');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert comuna_grupo_comunal');

    insert into comuna_grupo_comunal(
           id_simulacion,
           cod_grupo_comunal,
           cod_comuna)
    select p_id_simulacion,
           cod_grupo_comunal,
           cod_comuna
      from comuna_grupo_comunal
     where id_simulacion = -1;

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert comuna_grupo_comunal');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert clase');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert clase');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert calidad');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert calidad');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert mapeo_clase_calidad');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert mapeo_clase_calidad');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert calidad_linea');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert calidad_linea');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert datos_linea_terreno');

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
    
    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert datos_linea_terreno');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert dfl2');

    insert into dfl2(
           id_simulacion,
           rol,
           fraccion_dfl2)
    select p_id_simulacion,
           rol,
           fraccion_dfl2
      from dfl2
     where id_simulacion = -1;

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert dfl2');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert exencion_predio');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert exencion_predio');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_altura');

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
    
    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_altura');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_avaluo_global');

    insert into factor_avaluo_global(
           id_simulacion,
           eac_origen,
           factor)
    select p_id_simulacion,
           eac_origen,
           factor
      from factor_avaluo_global
     where id_simulacion = -1;
    
    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_avaluo_global');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_comercial');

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
    
    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_comercial');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_frente_fondo');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_frente_fondo');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_superficie');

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

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert factor_superficie');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert piso_comuna');

    insert into piso_comuna(
           id_simulacion,
           cod_comuna,
           piso)
    select p_id_simulacion,
           cod_comuna,
           piso
      from piso_comuna
     where id_simulacion = -1;

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert piso_comuna');

    commit;

    call inicia_tarea(p_id_simulacion, '0', 'insert_parametros, insert tasa_comuna');

    insert into tasa_comuna(
           id_simulacion,
           cod_comuna,
           tasa)
    select p_id_simulacion,
           cod_comuna,
           tasa
      from tasa_comuna
     where id_simulacion = -1;

    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros, insert tasa_comuna');
    call finaliza_tarea(p_id_simulacion, '0', 'insert_parametros');
    commit;
end;
//

delimiter ;
