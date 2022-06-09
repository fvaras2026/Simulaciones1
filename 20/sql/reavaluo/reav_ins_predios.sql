-- reav_ins_predios: insert predios (simulacion reavaluo)

use avaluo20;

delimiter ;
drop procedure if exists reav_ins_predios;
drop procedure if exists reav_ins_predios_comuna;

delimiter //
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
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    if tarea_finalizada(p_id_simulacion, '0', 'reav_ins_predios') then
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

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'reav_ins_predios() realizado');
    call finaliza_tarea(p_id_simulacion, '0', 'reav_ins_predios');
    commit;

    /*
    -- esto es de version 1.0:
	-- se actualiza cuota_comparacion y hay_sobretasa,
	-- para dejar preparado el calculo de contribuciones
	-- variando las tasas
	call prepara_calculo_contribuciones2(p_id_simulacion);
	*/
end;
//

create 
-- definer = jnavarro 
procedure reav_ins_predios_comuna(
    p_id_simulacion int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_predios_comuna');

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
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior_ext,
           avaluo_exento_anterior_ext,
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
           round(e.factor_actualizacion * p.avaluo_terreno),      -- avaluo terreno anterior
           round(e.factor_actualizacion * p.avaluo_construccion), -- avaluo construccion anterior
           round(e.factor_actualizacion * p.avaluo_total),        -- avaluo total anterior
           round(e.factor_actualizacion * p.avaluo_exento),       -- avaluo exento anterior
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
           and p.cod_comuna_cnp = p_cod_comuna_cnp
      join eac_base e 
            on e.eac_base = p.eac_base
           and e.eac = r.eac
     where r.id = p_id_simulacion;

    call finaliza_tarea(p_id_simulacion, p_cod_comuna_cnp, 'reav_ins_predios_comuna');
end;
//

delimiter ;
