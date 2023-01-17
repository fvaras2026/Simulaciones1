use avaluo20;

delimiter ;
drop procedure if exists insert_parametros;   -- todos los parametros
drop procedure if exists insert_parametros_1; -- antes de cargar los predios
drop procedure if exists insert_parametros_2; -- despues de cargar los predios

delimiter //
create 
-- definer = jnavarro
procedure insert_parametros(
    p_id_proceso int,
    p_id_parametros int
) modifies sql data
begin
    call insert_parametros_1(p_id_proceso, p_id_parametros);
    call insert_parametros_2(p_id_proceso, p_id_parametros);
    commit;
end;
//

create 
-- definer = jnavarro
procedure insert_parametros_1(
    p_id_proceso int,
    p_id_parametros int
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, '0', 'insert_parametros_1') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1');

    -- replicacion entradas

    /*
    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert factor_avaluo_global');

    insert into factor_avaluo_global(
           id_proceso,
           eac_origen,
           factor)
    select p_id_proceso,
           eac_origen,
           factor
      from factor_avaluo_global
     where id_proceso = p_id_parametros;
    
    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert factor_avaluo_global');
    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1');
    */
    
    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert eac_base');

    insert into eac_base(
           id_proceso,
           eac,
           eac_base,
           -- ipc,
           -- factor_actualizacion,
           factor_avaluo_global,
           procesar)
    select p_id_proceso,
           eac,
           eac_base,
           -- ipc,
           -- factor_actualizacion,
           factor_avaluo_global,
           procesar
      from eac_base
     -- JCN, 04/11: por ahora cargamos eac_base desde nuevos parametros!
     -- where id_proceso = p_id_parametros;
     where id_proceso = -1;
    
    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert eac_base');
    
    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert brtmpnosne');

    insert into brtmpnosne(
           id_proceso,
           rol)
    select p_id_proceso,
           b.rol
      from brtmpnosne b
     -- JCN, 04/11: por ahora cargamos brtmpnosne desde nuevos parametros!
     -- where b.id_proceso = p_id_parametros;
     where b.id_proceso = -1;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert brtmpnosne');

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert proceso_tasa');

    insert into proceso_tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           tasa)
    select p_id_proceso,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           es_final,
           tasa
      from proceso_tasa
     -- where id_proceso = p_id_parametros;
     where id_proceso = -1;

    insert into proceso_tasa_2(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2,
           es_final)
    select p_id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2,
           es_final
      from proceso_tasa_2
     where id_proceso = -1;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert proceso_tasa');

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert frente');

    insert into frente(
           id_proceso,
           rol,
           num_linea,
           frente)
    select p_id_proceso,
           p.rol,
           p.num_linea,
           p.frente
      from frente p
     where p.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert frente');

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert ubicacion');

    insert into ubicacion(
           id_proceso,
           rol,
           cod_ubicacion)
    select p_id_proceso,
           p.rol,
           p.cod_ubicacion
      from ubicacion p
     where p.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert ubicacion');

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1');
    commit;
end;
//

create 
-- definer = jnavarro
procedure insert_parametros_2(
    p_id_proceso int,
    p_id_parametros int
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, '0', 'insert_parametros_2') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2');

    -- replicacion entradas

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert beneficio_adulto_mayor');

    insert into beneficio_adulto_mayor(
           id_proceso,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa)
    select p_id_proceso,
           b.rol,
           b.contribucion_neta,
           b.contribucion_adicional,
           b.contribucion_sobretasa
      from beneficio_adulto_mayor b
      join predio p
            on p.id_proceso = p_id_proceso
           and p.rol_actual = b.rol 
     where b.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert beneficio_adulto_mayor');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert brsimsobretasa');

    insert into brsimsobretasa(
           id_proceso,
           rol)
    select p_id_proceso,
           b.rol
      from brsimsobretasa b
      join predio p
            on p.id_proceso = p_id_proceso
           and p.rol_actual = b.rol 
     where b.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert brsimsobretasa');
    
    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert grupo_comunal');

    insert into grupo_comunal(
           id_proceso,
           cod_grupo_comunal,
           factor)
    select p_id_proceso,
           cod_grupo_comunal,
           factor
      from grupo_comunal
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert grupo_comunal');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert comuna_grupo_comunal');

    insert into comuna_grupo_comunal(
           id_proceso,
           cod_grupo_comunal,
           cod_comuna)
    select p_id_proceso,
           cod_grupo_comunal,
           cod_comuna
      from comuna_grupo_comunal
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert comuna_grupo_comunal');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert clase');

    insert into clase(
           id_proceso,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion)
    select p_id_proceso,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion
      from clase
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert clase');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad');

    insert into calidad(
           id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           descripcion)
    select p_id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           descripcion
      from calidad
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad_pesos');

    insert into calidad_pesos(
           id_proceso,
           eac,
           semestre,
           cod_clase,
           calidad,
           valor_pesos,
           descripcion)
    select p_id_proceso,
           eac,
           semestre,
           cod_clase,
           calidad,
           valor_pesos,
           descripcion
      from calidad_pesos
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad_pesos');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert mapeo_clase_calidad');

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
           p_id_proceso,
           cod_clase,
           calidad
      from mapeo_clase_calidad
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert mapeo_clase_calidad');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad_linea');

    insert into calidad_linea(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad)
    select p_id_proceso,
           c.cod_comuna,
           c.manzana,
           c.rol,
           c.num_linea,
           c.calidad
      from calidad_linea c
      join predio p
            on p.id_proceso = p_id_proceso
           and p.rol_actual = c.rol 
     where c.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad_linea');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert datos_linea_terreno');

    -- insert datos_linea_terreno a nivel de predio o de linea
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
    select p_id_proceso,
           d.cod_comuna,
           d.manzana,
           d.rol,
           d.num_linea,
           d.cod_ah,
           d.cod_excepcion,
           d.factor_excepcion,
           d.factor_guia_terreno
      from datos_linea_terreno d
      join predio p
            on p.id_proceso = p_id_proceso
           and p.rol_actual = d.rol 
     -- where d.id_proceso = p_id_parametros;
     where d.id_proceso = -1;
    
    -- insert datos_linea_terreno a nivel de manzana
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
    select p_id_proceso,
           d.cod_comuna,
           d.manzana,
           d.rol,
           d.num_linea,
           d.cod_ah,
           d.cod_excepcion,
           d.factor_excepcion,
           d.factor_guia_terreno
      from datos_linea_terreno d
     -- where d.id_proceso = p_id_parametros
     where d.id_proceso = -1
       and d.rol is null
       and exists (select 1
                     from predio p
                    where p.id_proceso = p_id_proceso
                      and p.cod_comuna = d.cod_comuna
                      and p.manzana = d.manzana);

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert datos_linea_terreno');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert area_homogenea');

    insert into area_homogenea(
           id_proceso,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf)
    select p_id_proceso,
           a.cod_comuna,
           a.cod_ah,
           a.nombre_ah,
           a.factor,
           a.superficie_maxima,
           a.valor_uf
      from area_homogenea a
     where a.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert area_homogenea');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert dfl2');

    insert into dfl2(
           id_proceso,
           rol,
           fraccion_dfl2)
    select p_id_proceso,
           d.rol,
           d.fraccion_dfl2
      from dfl2 d
      join predio p
            on p.id_proceso = p_id_proceso
           and p.rol_actual = d.rol 
     where d.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert dfl2');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert exencion_predio');

    insert into exencion_predio(
           id_proceso,
           rol,
           cod_exencion,
           factor_exencion)
    select p_id_proceso,
           e.rol,
           e.cod_exencion,
           e.factor_exencion
      from exencion_predio e
      join predio p
            on p.id_proceso = p_id_proceso
           and p.rol_actual = e.rol 
     where e.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert exencion_predio');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_altura');

    insert into factor_altura(
           id_proceso,
           cod_comuna,
           cod_ah,
           -- cod_ubicacion,
           piso_desde,
           piso_hasta,
           factor)
    select p_id_proceso,
           f.cod_comuna,
           f.cod_ah,
           -- cod_ubicacion,
           f.piso_desde,
           f.piso_hasta,
           f.factor
      from factor_altura f
     where f.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_altura');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_comercial');

    insert into factor_comercial(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector)
    select p_id_proceso,
           f.cod_comuna,
           f.manzana,
           f.rol,
           f.num_linea,
           f.factor_guia,
           f.factor_corrector
      from factor_comercial f
      join predio p
            on p.id_proceso = p_id_proceso
           and p.rol_actual = f.rol 
     where f.id_proceso = p_id_parametros;
    
    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_comercial');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_frente_fondo');

    insert into factor_frente_fondo(
           id_proceso,
           inicio_cuo,
           fin_cuo,
           factor)
    select p_id_proceso,
           inicio_cuo,
           fin_cuo,
           factor
      from factor_frente_fondo
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_frente_fondo');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_superficie');

    insert into factor_superficie(
           id_proceso,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor)
    select p_id_proceso,
           f.cod_comuna,
           f.cod_ah,
           f.superficie_desde,
           f.superficie_hasta,
           f.factor
      from factor_superficie f
     where f.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_superficie');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert piso_comuna');

    insert into piso_comuna(
           id_proceso,
           cod_comuna,
           piso)
    select p_id_proceso,
           p.cod_comuna,
           p.piso
      from piso_comuna p
     where p.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert piso_comuna');

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2');
    commit;
end;
//

delimiter ;
