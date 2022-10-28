use avaluo20;

delimiter ;
drop procedure if exists restore_parametros;

delimiter //
create 
-- definer = jnavarro
procedure restore_parametros(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, '0', 'restore_parametros') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert eac_base');

    delete from eac_base where id_proceso = -1;
    insert into eac_base(
           id_proceso,
           eac,
           eac_base,
           factor_avaluo_global,
           procesar)
    select -1,
           eac,
           eac_base,
           factor_avaluo_global,
           procesar
      from eac_base
     where id_proceso = p_id_proceso;
    
    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert eac_base');
    
    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert brtmpnosne');

    delete from brtmpnosne where id_proceso = -1;
    insert into brtmpnosne(
           id_proceso,
           rol)
    select -1,
           b.rol
      from brtmpnosne b
     where b.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert brtmpnosne');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert proceso_tasa');

    delete from proceso_tasa where id_proceso = -1;
    insert into proceso_tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           tasa)
    select -1,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           tasa
      from proceso_tasa
     where id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert proceso_tasa');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert beneficio_adulto_mayor');

    delete from beneficio_adulto_mayor where id_proceso = -1;
    insert into beneficio_adulto_mayor(
           id_proceso,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa)
    select -1,
           b.rol,
           b.contribucion_neta,
           b.contribucion_adicional,
           b.contribucion_sobretasa
      from beneficio_adulto_mayor b
     where b.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert beneficio_adulto_mayor');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert brsimsobretasa');

    delete from brsimsobretasa where id_proceso = -1;
    insert into brsimsobretasa(
           id_proceso,
           rol)
    select -1,
           b.rol
      from brsimsobretasa b
     where b.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert brsimsobretasa');
    
    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert grupo_comunal');

    delete from grupo_comunal where id_proceso = -1;
    insert into grupo_comunal(
           id_proceso,
           cod_grupo_comunal,
           factor)
    select -1,
           cod_grupo_comunal,
           factor
      from grupo_comunal
     where id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert grupo_comunal');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert comuna_grupo_comunal');

    delete from comuna_grupo_comunal where id_proceso = -1;
    insert into comuna_grupo_comunal(
           id_proceso,
           cod_grupo_comunal,
           cod_comuna)
    select -1,
           cod_grupo_comunal,
           cod_comuna
      from comuna_grupo_comunal
     where id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert comuna_grupo_comunal');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert clase');

    delete from clase where id_proceso = -1;
    insert into clase(
           id_proceso,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion)
    select -1,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion
      from clase
     where id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert clase');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert calidad');

    delete from calidad where id_proceso = -1;
    insert into calidad(
           id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           descripcion)
    select -1,
           cod_clase,
           calidad,
           valor_uf,
           descripcion
      from calidad
     where id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert calidad');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert mapeo_clase_calidad');

    delete from mapeo_clase_calidad where id_proceso = -1;
    insert into mapeo_clase_calidad(
           eac_origen,
           cod_clase_origen,
           calidad_origen,
           id_proceso,
           cod_clase,
           calidad)
    select eac_origen,
           cod_clase_origen,
           calidad_origen,
           -1,
           cod_clase,
           calidad
      from mapeo_clase_calidad
     where id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert mapeo_clase_calidad');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert calidad_linea');

    delete from calidad_linea where id_proceso = -1;
    insert into calidad_linea(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad)
    select -1,
           c.cod_comuna,
           c.manzana,
           c.rol,
           c.num_linea,
           c.calidad
      from calidad_linea c
     where c.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert calidad_linea');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert datos_linea_terreno');

    -- insert datos_linea_terreno a nivel de predio o de linea
    delete from datos_linea_terreno where id_proceso = -1;
    insert into datos_linea_terreno(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select -1,
           d.cod_comuna,
           d.manzana,
           d.rol,
           d.num_linea,
           d.cod_ah,
           d.cod_excepcion,
           d.factor_excepcion,
           d.factor_guia_terreno
      from datos_linea_terreno d
     where d.id_proceso = p_id_proceso;
    
    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert datos_linea_terreno');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert area_homogenea');

    delete from area_homogenea where id_proceso = -1;
    insert into area_homogenea(
           id_proceso,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf)
    select -1,
           a.cod_comuna,
           a.cod_ah,
           a.nombre_ah,
           a.factor,
           a.superficie_maxima,
           a.valor_uf
      from area_homogenea a
     where a.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert area_homogenea');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert dfl2');

    delete from dfl2 where id_proceso = -1;
    insert into dfl2(
           id_proceso,
           rol,
           fraccion_dfl2)
    select -1,
           d.rol,
           d.fraccion_dfl2
      from dfl2 d
     where d.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert dfl2');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert exencion_predio');

    delete from exencion_predio where id_proceso = -1;
    insert into exencion_predio(
           id_proceso,
           rol,
           cod_exencion,
           factor_exencion)
    select -1,
           e.rol,
           e.cod_exencion,
           e.factor_exencion
      from exencion_predio e
     where e.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert exencion_predio');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_altura');

    delete from factor_altura where id_proceso = -1;
    insert into factor_altura(
           id_proceso,
           cod_comuna,
           cod_ah,
           piso_desde,
           piso_hasta,
           factor)
    select -1,
           f.cod_comuna,
           f.cod_ah,
           f.piso_desde,
           f.piso_hasta,
           f.factor
      from factor_altura f
     where f.id_proceso = p_id_proceso;
    
    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_altura');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_comercial');

    delete from factor_comercial where id_proceso = -1;
    insert into factor_comercial(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector)
    select -1,
           f.cod_comuna,
           f.manzana,
           f.rol,
           f.num_linea,
           f.factor_guia,
           f.factor_corrector
      from factor_comercial f
     where f.id_proceso = p_id_proceso;
    
    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_comercial');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_frente_fondo');

    delete from factor_frente_fondo where id_proceso = -1;
    insert into factor_frente_fondo(
           id_proceso,
           inicio_cuo,
           fin_cuo,
           factor)
    select -1,
           inicio_cuo,
           fin_cuo,
           factor
      from factor_frente_fondo
     where id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_frente_fondo');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_superficie');

    delete from factor_superficie where id_proceso = -1;
    insert into factor_superficie(
           id_proceso,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor)
    select -1,
           f.cod_comuna,
           f.cod_ah,
           f.superficie_desde,
           f.superficie_hasta,
           f.factor
      from factor_superficie f
     where f.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert factor_superficie');

    call inicia_tarea(p_id_proceso, '0', 'restore_parametros, insert piso_comuna');

    delete from piso_comuna where id_proceso = -1;
    insert into piso_comuna(
           id_proceso,
           cod_comuna,
           piso)
    select -1,
           p.cod_comuna,
           p.piso
      from piso_comuna p
     where p.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'restore_parametros, insert piso_comuna');
    call cierra_tarea(p_id_proceso, '0', 'restore_parametros');
end;
//

delimiter ;
