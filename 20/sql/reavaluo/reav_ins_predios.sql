-- reav_ins_predios: insert predios (simulacion reavaluo)

use avaluo20;

delimiter ;
drop procedure if exists reav_ins_predios;
drop procedure if exists reav_ins_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_predios(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_simulacion, p_cod_comuna, 'reav_ins_predios') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'reav_ins_predios');

    insert into predio(
           id_simulacion,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           rol_padre,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_ah_anterior,
           cod_destino,
           cod_ubicacion,
           superficie,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           -- factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           -- factor_exencion2,
           otro,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior_hist,
           avaluo_exento_anterior_hist,
           avaluo_exento_anterior_ext,
           factor_actualizacion,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_sobretasa,
           avaluo_global,

           -- otros
           factor_avaluo_global,
           hay_reavaluo,
           hay_sobretasa
           )
    select p_id_simulacion,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_ah, -- cod_ah_anterior
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.cod_exencion1,
           p.ano_exencion1,
           -- factor_exencion1,
           p.cod_exencion2,
           p.ano_exencion2,
           -- factor_exencion2,
           p.otro,
           case when p.cod_destino = 'H' then coalesce(t.tasa, sant.tasa_menor)
                                         else coalesce(t.tasa, sant.tasa_mayor)
           end,
           coalesce(t.tasa, sant.tasa_mayor),
           case when p.cod_destino = 'H' then coalesce(t.tasa, r.tasa_menor)
                                         else coalesce(t.tasa, r.tasa_mayor)
           end,
           coalesce(t.tasa, r.tasa_mayor),
           p.avaluo_terreno,         -- avaluo terreno anterior
           p.avaluo_construccion,    -- avaluo construccion anterior
           p.avaluo_total,           -- avaluo total anterior
           p.avaluo_exento,          -- avaluo exento anterior
           cnt.cnt_pre_avl_exe_ajus, -- avaluo exento anterior ajustado (por que? como generar este dato,
                                     --                                  para no depender del proceso de informatica?)
           e.factor_actualizacion,
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_sobretasa,
           p.avaluo_global,

           -- otros
           1, -- factor avaluo global
           0, -- hay reavaluo
           0  -- hay sobretasa
      from simulacion r -- simulacion reavaluo
      join simulacion c -- simulacion catastro
            on c.simulacion = r.simulacion_catastro
           and c.origen = 'C' 
      join predio p
            on p.id_simulacion = c.id
           and p.cod_comuna = p_cod_comuna
      join simulacion sant
            on sant.eac = p.eac_base
           and sant.es_final = 1 
      join eac_base e 
            on e.eac_base = p.eac_base
           and e.eac = r.eac
      left join tasa_comuna t 
            on t.id_simulacion = p_id_simulacion
           and t.cod_comuna = p.cod_comuna

      -- para cargar el avaluo exento anterior desde stg_contribucion,
      -- si es que existe (de lo contrario, hay que ver de donde leer el dato)
      left join avaluo20_stage.stg_contribucion cnt
            on cnt.rol = p.rol

     where r.id = p_id_simulacion;

    call cierra_tarea(p_id_simulacion, p_cod_comuna, 'reav_ins_predios');
end;
//

/*
create 
-- definer = jnavarro 
procedure reav_ins_predios(
    p_id_simulacion int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      where cod_comuna = '01211'   -- Iquique
--      where cod_comuna in ('01201',   -- Iquique
--                           '01211',   -- Alto Hospicio
--                           '03201',   -- Copiapo
--                           '05301',   -- Valparaiso
--                           '14505')   -- Padre Hurtado
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    if tarea_cerrada(p_id_simulacion, '0', 'reav_ins_predios') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, '0', 'reav_ins_predios');

    open l_cur_comuna;
    read_loop: loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call reav_ins_predios_comuna(p_id_simulacion, l_cod_comuna);

        insert into log(id_simulacion, texto) values(p_id_simulacion, concat('insert into avaluo20.predio realizado para comuna ', l_cod_comuna));
        commit;

    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_simulacion, '0', 'reav_ins_predios');
    commit;

    -- esto es de version 1.0:
	-- se actualiza cuota_comparacion y hay_sobretasa,
	-- para dejar preparado el calculo de contribuciones
	-- variando las tasas
    -- call prepara_calculo_contribuciones2(p_id_simulacion);
end;
//
*/

delimiter ;
