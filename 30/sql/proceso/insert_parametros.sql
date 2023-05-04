use avaluo30;

delimiter ;
drop procedure if exists avaluo30.insert_parametros;   -- todos los parametros
drop procedure if exists avaluo30.insert_parametros_1; -- antes de cargar los predios
drop procedure if exists avaluo30.insert_parametros_2; -- despues de cargar los predios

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
    declare l_procesa_suelo decimal(1,0);
    declare l_procesa_terreno decimal(1,0);

    if tarea_cerrada(p_id_proceso, '0', 'insert_parametros_1') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1');

    -- replicacion entradas

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert eac_base');

    select t.procesa_suelo,
           t.procesa_terreno
      into l_procesa_suelo,
           l_procesa_terreno
      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.tipo_serie t
            on t.codigo = e.serie
           and t.detalle = coalesce(e.detalle, '')
     where s.id = p_id_proceso;
    
    insert into av30_proceso.eac_base(
           id_proceso,
           eac_base,
           factor_avaluo_global,
           procesar)
    select p_id_proceso,
           eac_base,
           factor_avaluo_global,
           procesar
      from av30_proceso.eac_base
     -- JCN, 04/11: por ahora cargamos eac_base desde nuevos parametros!
     -- where id_proceso = p_id_parametros;
     where id_proceso = -1;
    
    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert eac_base');
    
    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert sne');

    insert into av30_param_predio.sne(
           id_proceso,
           rol)
    select p_id_proceso,
           b.rol
      from av30_param_predio.sne b
     -- JCN, 04/11: por ahora cargamos brtmpnosne desde nuevos parametros!
     -- where b.id_proceso = p_id_parametros;
     where b.id_proceso = -1;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert sne');

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert tasa');

    insert into av30_param_giro.tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           es_final,
           tasa)
    select p_id_proceso,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           es_final,
           tasa
      from av30_param_giro.tasa
     -- where id_proceso = p_id_parametros;
     where id_proceso = -1;

    /*
    insert into av30_param_giro.tasas(
           id_proceso,
           cod_comuna,
           cod_destino,
           es_final,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2,
           descripcion)
    select p1.id_proceso,
           p1.cod_comuna,
           p1.cod_destino,
           p1.es_final,
           p1.avaluo_desde avaluo1,
           p1.tasa tasa1,
           p1.avaluo_hasta avaluo2,
           p2.tasa tasa2,
           p1.descripcion
      from av30_param_giro.tasa p1
      left join av30_param_giro.tasa p2
            on p2.id_proceso = p1.id_proceso
           and p2.es_final = 1
           and coalesce(p2.cod_comuna, '_') = coalesce(p1.cod_comuna, '_')
           and coalesce(p2.cod_destino, '_') = coalesce(p1.cod_destino, '_')
           and p2.avaluo_desde = p1.avaluo_hasta
     where p1.id_proceso = p_id_proceso
       and p1.es_final = 1 
       and (p1.avaluo_hasta is null or p1.tasa > 0)
           -- descarta tramo destino con tasa 0
       and (coalesce(p1.cod_destino, '_') <> 'H' or p1.avaluo_hasta is not null)
           -- descarta tramo habitacional max (pq es parte 2 de registro)
           ;
    */

    -- reset (tabla temporal)
    delete from av30_param_giro.tasas;

    -- tasas de comunas exentas
    insert into av30_param_giro.tasas(
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1)
    select c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_param_giro.tasa t1
            on t1.id_proceso = p_id_proceso
           and t1.es_final = 1
           and t1.cod_comuna = c.codigo
           and t1.cod_destino is null;

    -- tasas de destinos particulares
    insert into av30_param_giro.tasas(
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2)
    select c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa,
           t2.avaluo_desde,
           t2.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_param_giro.tasa t1
            on t1.id_proceso = p_id_proceso
           and t1.es_final = 1
           and t1.cod_destino = d.codigo
           and t1.cod_comuna is null
           and t1.tasa > 0
           and (coalesce(t1.cod_destino, '_') <> 'H' or t1.avaluo_hasta is not null)
      left join av30_param_giro.tasa t2
            on t2.id_proceso = t1.id_proceso
           and t2.es_final = 1
           and t2.cod_destino = d.codigo
           and t2.cod_comuna is null
           and t2.tasa > 0
           and t2.avaluo_desde = t1.avaluo_hasta
      left join av30_param_giro.tasas ts
            on ts.cod_comuna = c.codigo
           and ts.cod_destino = d.codigo
     where ts.cod_comuna is null;

    -- tasas de comunas y destinos generales
    insert into av30_param_giro.tasas(
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1)
    select c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_param_giro.tasa t1
            on t1.id_proceso = p_id_proceso
           and t1.es_final = 1
           and t1.cod_destino is null
           and t1.cod_comuna is null
           and t1.tasa > 0
      left join av30_param_giro.tasas ts
            on ts.cod_comuna = c.codigo
           and ts.cod_destino = d.codigo
     where ts.cod_comuna is null;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert tasa');

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert ubicacion');

    insert into av30_param_predio.ubicacion(
           id_proceso,
           rol,
           cod_ubicacion)
    select p_id_proceso,
           p.rol,
           p.cod_ubicacion
      from av30_param_predio.ubicacion p
     where p.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert ubicacion');

    if l_procesa_terreno = 1 then
        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_1, insert frente');

        insert into av30_param_terreno.frente(
               id_proceso,
               rol,
               num_linea,
               frente)
        select p_id_proceso,
               p.rol,
               p.num_linea,
               p.frente
          from av30_param_terreno.frente p
         where p.id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_1, insert frente');
    end if;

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
    declare l_procesa_suelo decimal(1,0);
    declare l_procesa_terreno decimal(1,0);

    if tarea_cerrada(p_id_proceso, '0', 'insert_parametros_2') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2');

    -- replicacion entradas

    select t.procesa_suelo,
           t.procesa_terreno
      into l_procesa_suelo,
           l_procesa_terreno
      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.tipo_serie t
            on t.codigo = e.serie
           and t.detalle = coalesce(e.detalle, '')
     where s.id = p_id_proceso;
    
    -- parametros construccion

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert grupo_comunas');

    insert into av30_param_construccion.grupo_comunas(
           id_proceso,
           cod_grupo_comunas,
           factor)
    select p_id_proceso,
           cod_grupo_comunas,
           factor
      from av30_param_construccion.grupo_comunas
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert grupo_comunas');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert comuna_grupo_comunas');

    insert into av30_param_construccion.comuna_grupo_comunas(
           id_proceso,
           cod_grupo_comunas,
           cod_comuna)
    select p_id_proceso,
           cod_grupo_comunas,
           cod_comuna
      from av30_param_construccion.comuna_grupo_comunas
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert comuna_grupo_comunas');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert clase');

    insert into av30_param_construccion.clase(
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
      from av30_param_construccion.clase
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert clase');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad');

    insert into av30_param_construccion.calidad(
           id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           valor_pesos,
           descripcion)
    select p_id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           valor_pesos,
           descripcion
      from av30_param_construccion.calidad
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert cambio_clase_calidad');

    insert into av30_param_construccion.cambio_clase_calidad(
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
      from av30_param_construccion.cambio_clase_calidad
     where id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert cambio_clase_calidad');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad_linea');

    insert into av30_param_construccion.calidad_linea(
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
      from av30_param_construccion.calidad_linea c
      join av30_proceso.proceso s
            on s.id = c.id_proceso
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.rol_actual = c.rol 
     where c.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert calidad_linea');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_comercial');

    insert into av30_param_construccion.factor_comercial(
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
      from av30_param_construccion.factor_comercial f
      join av30_proceso.proceso s
            on s.id = f.id_proceso
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.rol_actual = f.rol 
     where f.id_proceso = p_id_parametros;
    
    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_comercial');

    commit;

    /*
    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert piso_comuna');

    insert into av30_param_construccion.piso_comuna(
           id_proceso,
           cod_comuna,
           piso)
    select p_id_proceso,
           p.cod_comuna,
           p.piso
      from av30_param_construccion.piso_comuna p
     where p.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert piso_comuna');

    commit;
    */

    -- parametros suelo

    if l_procesa_suelo = 1 then
        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert av30_param_suelo.comuna_grupo_comunas');

        insert into av30_param_suelo.comuna_grupo_comunas(
               id_proceso,
               cod_comuna,
               cod_grupo_comunas)
        select p_id_proceso,
               cgc.cod_comuna,
               cgc.cod_grupo_comunas
          from av30_param_suelo.comuna_grupo_comunas cgc
         where cgc.id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert av30_param_suelo.comuna_grupo_comunas');

        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert av30_param_suelo.rebaja_camino');

        insert into av30_param_suelo.rebaja_camino(
               id_proceso,
               cod_grupo_comunas,
               tipo_camino,
               distancia_desde,
               distancia_hasta,
               porcentaje_deduccion)
        select p_id_proceso,
               rc.cod_grupo_comunas,
               rc.tipo_camino,
               rc.distancia_desde,
               rc.distancia_hasta,
               rc.porcentaje_deduccion
          from av30_param_suelo.rebaja_camino rc
         where rc.id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert av30_param_suelo.rebaja_camino');

        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert av30_param_suelo.valor_suelo');

        insert into av30_param_suelo.valor_suelo(
               id_proceso,
               cod_comuna,
               sector,
               clase,
               valor)
        select p_id_proceso,
               vs.cod_comuna,
               vs.sector,
               vs.clase,
               vs.valor
          from av30_param_suelo.valor_suelo vs
         where vs.id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert av30_param_suelo.valor_suelo');
        commit;
    end if;

    -- parametros terreno

    if l_procesa_terreno = 1 then
        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert area_homogenea');

        insert into av30_param_terreno.area_homogenea(
               id_proceso,
               cod_comuna,
               cod_ah,
               nombre_ah,
               factor,
               superficie_maxima,
               valor_uf,
               valor_pesos)
        select p_id_proceso,
               a.cod_comuna,
               a.cod_ah,
               a.nombre_ah,
               a.factor,
               a.superficie_maxima,
               a.valor_uf,
               a.valor_pesos
          from av30_param_terreno.area_homogenea a
         where a.id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert area_homogenea');
        commit;

        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert datos_linea');

        -- insert datos_linea_terreno a nivel de predio o de linea
        insert into av30_param_terreno.datos_linea(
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
          from av30_param_terreno.datos_linea d
          join av30_proceso.proceso s
                on s.id = p_id_proceso
          join av30_catastro.predio p
                on p.id_proceso = s.id_catastro
               and p.rol_actual = d.rol 
         where d.id_proceso = -1;
    
        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert datos_linea');
        commit;

        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_altura');

        insert into av30_param_terreno.factor_altura(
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
          from av30_param_terreno.factor_altura f
         where f.id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_altura');
        commit;

        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_frente_fondo');

        insert into av30_param_terreno.factor_frente_fondo(
               id_proceso,
               cuociente_desde,
               cuociente_hasta,
               factor)
        select p_id_proceso,
               cuociente_desde,
               cuociente_hasta,
               factor
          from av30_param_terreno.factor_frente_fondo
         where id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_frente_fondo');
        commit;

        call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_superficie');

        insert into av30_param_terreno.factor_superficie(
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
          from av30_param_terreno.factor_superficie f
         where f.id_proceso = p_id_parametros;

        call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert factor_superficie');
        commit;
    end if;

    -- parametros predios

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert dfl2');

    insert into av30_param_predio.dfl2(
           id_proceso,
           rol,
           fraccion_dfl2)
    select p_id_proceso,
           d.rol,
           d.fraccion_dfl2
      from av30_param_predio.dfl2 d
      join av30_proceso.proceso s
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.rol_actual = d.rol 
     where d.id_proceso = p_id_parametros;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert dfl2');

    commit;

    -- parametros giro
    
    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert beneficio_adulto_mayor');

    insert into av30_param_giro.beneficio_adulto_mayor(
           id_proceso,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa)
    select s.id,
           b.rol,
           b.contribucion_neta,
           b.contribucion_adicional,
           b.contribucion_sobretasa
      from av30_proceso.proceso s
      join av30_param_giro.beneficio_adulto_mayor b
            on b.id_proceso = p_id_parametros
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.rol_actual = b.rol 
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert beneficio_adulto_mayor');

    commit;

    call inicia_tarea(p_id_proceso, '0', 'insert_parametros_2, insert sin_sobretasa');

    insert into av30_param_giro.sin_sobretasa(
           id_proceso,
           rol)
    select s.id,
           b.rol
      from av30_proceso.proceso s
      join av30_param_giro.sin_sobretasa b
            on b.id_proceso = p_id_parametros
      join av30_catastro.predio p
            on p.id_proceso = s.id_catastro
           and p.rol_actual = b.rol 
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2, insert sin_sobretasa');
    
    commit;

    call cierra_tarea(p_id_proceso, '0', 'insert_parametros_2');
    commit;
end;
//

delimiter ;
