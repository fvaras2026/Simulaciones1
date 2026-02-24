delimiter ;

drop procedure if exists avaluo30.sim_pais;
drop procedure if exists avaluo30.sim_comuna;
drop procedure if exists avaluo30.sim_predio;
drop procedure if exists avaluo30.sim_main;
drop procedure if exists avaluo30.sim_repite_pais;
drop procedure if exists avaluo30.sim_repite_comuna;
drop procedure if exists avaluo30.sim_repite_predio;
drop procedure if exists avaluo30.sim_repite;
drop function  if exists avaluo30.sim_get_catastro;
drop function  if exists avaluo30.sim_get_simulacion;
drop procedure if exists avaluo30.sim_crea_proceso;
drop procedure if exists avaluo30.sim_copia_proceso;
drop procedure if exists avaluo30.sim_procesa;

/*
call avaluo30.sim_main(
    'NAG 2026, sim inicial',
    1.23,
    'catastro',
    'simulacion',
    null, -- p_cod_direccion_regional
    '01101',
    '2026, sim 6',
    null, -- p_rol
    @p_id_proceso);
*/

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.sim_pais(
    p_nombre_parametros varchar(100),
    p_tasa decimal(5,3),
    p_descripcion varchar(100),
    out p_id_proceso int
) modifies sql data
begin
    call avaluo30.crea_comuna_proceso(
        null, -- p_cod_direccion_regional,
        null  -- p_cod_comuna
    );

    call avaluo30.sim_main(
        p_nombre_parametros,
        p_tasa,
        'catastro',
        'simulacion',
        p_descripcion,
        null, -- p_rol
        p_id_proceso
    );
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_comuna(
    p_nombre_parametros varchar(100),
    p_tasa decimal(5,3),
    p_cod_direccion_regional varchar(5),
    p_cod_comuna varchar(5),
    p_descripcion varchar(100),
    out p_id_proceso int
) modifies sql data
begin
    call avaluo30.crea_comuna_proceso(
        p_cod_direccion_regional,
        p_cod_comuna
    );

    call avaluo30.sim_main(
        p_nombre_parametros,
        p_tasa,
        'catastro',
        'simulacion',
        p_descripcion,
        null, -- p_rol
        p_id_proceso
    );
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_predio(
    p_nombre_parametros varchar(100),
    p_tasa decimal(5,3),
    p_descripcion varchar(100),
    p_rol varchar(15),
    out p_id_proceso int
) modifies sql data
begin
    call avaluo30.crea_comuna_proceso(
        null,               -- direccion regional
        substr(p_rol, 1, 5) -- comuna
    );

    call avaluo30.sim_main(
        p_nombre_parametros,
        p_tasa,
        'catastro',
        'simulacion',
        p_descripcion,
        p_rol,
        p_id_proceso
    );
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_main(
    p_nombre_parametros varchar(100),
    p_tasa decimal(5,3),
    p_tipo_catastro varchar(10),
    p_tipo_simulacion varchar(50),
    p_descripcion varchar(100),
    p_rol varchar(15),
    out p_id_proceso int
) modifies sql data
begin
    set autocommit = 0;

    call avaluo30.sim_crea_proceso(
        p_nombre_parametros,
        p_tasa,
        p_tipo_catastro,
        p_tipo_simulacion,
        p_descripcion,
        p_id_proceso
    );

    commit;

    call avaluo30.sim_procesa(p_id_proceso, p_rol);

    commit;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_repite_predio(
    p_id_proceso int,
    p_rol varchar(15)
) modifies sql data
begin
    call avaluo30.crea_comuna_proceso(
        null,               -- direccion regional
        substr(p_rol, 1, 5) -- comuna
    );

    call avaluo30.sim_repite(
        p_id_proceso,
        p_rol
    );
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_repite(
    p_id_proceso int,
    -- p_cod_direccion_regional varchar(5),
    -- p_cod_comuna varchar(5),
    p_rol varchar(15)
) modifies sql data
begin
    declare l_id_proceso int;

    set autocommit = 0;

    call avaluo30.sim_copia_proceso(
        p_id_proceso,
        0,
        l_id_proceso
    );

    commit;

    -- call avaluo30.crea_comuna_proceso(
        -- p_cod_direccion_regional,
        -- p_cod_comuna
    -- );

    call avaluo30.sim_procesa(l_id_proceso, p_rol);

    commit;
end;
//

create 
-- definer = jnavarro
function avaluo30.sim_get_catastro(
    p_nombre_parametros varchar(100),
    p_tipo_catastro varchar(10)
) returns int
deterministic
begin
    declare l_id_catastro int;

    select max(c.id)
      into l_id_catastro
      from av30_catastro.catastro c
      join av30_proceso.param_proceso pp 
            on pp.nombre = p_nombre_parametros
           and c.eac = pp.eac
     where c.tipo = p_tipo_catastro;

    if l_id_catastro is null then
        signal sqlstate '45000' 
           set message_text = 'no se encuentra catastro';
    end if;

    return l_id_catastro;
end;
//

create 
-- definer = jnavarro
function avaluo30.sim_get_simulacion(
    p_nombre_parametros varchar(100),
    p_tipo_simulacion varchar(10)
) returns int
deterministic
begin
    declare l_simulacion int;

    select max(s.simulacion)
      into l_simulacion
      from av30_proceso.param_proceso pp 
      join av30_proceso.proceso s
            on s.tipo = p_tipo_simulacion
           and s.eac = pp.eac
     where pp.nombre = p_nombre_parametros
       and s.simulacion < 1000; -- las simulaciones >= 1000 son un espacio para otras simulaciones

    return l_simulacion;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_crea_proceso(
    p_nombre_parametros varchar(100),
    p_tasa decimal(5,3),
    p_tipo_catastro varchar(10),
    p_tipo_simulacion varchar(50),
    p_descripcion varchar(100),
    out p_id_proceso int
) modifies sql data
begin
    declare l_count_procesos int;
    declare l_id_catastro int;
    declare l_simulacion int;

    set l_id_catastro = avaluo30.sim_get_catastro(p_nombre_parametros, p_tipo_catastro);
    set l_simulacion = avaluo30.sim_get_simulacion(p_nombre_parametros, p_tipo_simulacion);

    select count(*)
      into l_count_procesos
      from av30_proceso.param_proceso pp 
      left join av30_proceso.param_compuesto fag
            on fag.nombre = 'factor_avaluo_global' 
           and fag.eac = pp.eac 
           and fag.activo = 1
      -- param suelo
      left join av30_proceso.param_compuesto fdc
            on fdc.nombre = 'factor_distancia_camino' 
           and fdc.eac = pp.eac 
           and fdc.activo = 1
      left join av30_proceso.param_compuesto vsu
            on vsu.nombre = 'valor_suelo' 
           and vsu.eac = pp.eac 
           and vsu.activo = 1
      -- param terreno
      left join av30_proceso.param_compuesto aho
            on aho.nombre = 'area_homogenea' 
           and aho.eac = pp.eac 
           and aho.activo = 1
      left join av30_proceso.param_compuesto dtp
            on dtp.nombre = 'datos_terreno_predio' 
           and dtp.eac = pp.eac 
           and dtp.activo = 1
      left join av30_proceso.param_compuesto dtl
            on dtl.nombre = 'datos_terreno_linea' 
           and dtl.eac = pp.eac 
           and dtl.activo = 1
      left join av30_proceso.param_compuesto fal
            on fal.nombre = 'factor_altura' 
           and fal.eac = pp.eac 
           and fal.activo = 1
      left join av30_proceso.param_compuesto fff
            on fff.nombre = 'factor_frente_fondo' 
           and fff.eac = pp.eac 
           and fff.activo = 1
      left join av30_proceso.param_compuesto fsu
            on fsu.nombre = 'factor_superficie' 
           and fsu.eac = pp.eac 
           and fsu.activo = 1
      left join av30_proceso.param_compuesto frn
            on frn.nombre = 'frente' 
           and frn.eac = pp.eac 
           and frn.activo = 1
      left join av30_proceso.param_compuesto vte
            on vte.nombre = 'valor_terreno' 
           and vte.eac = pp.eac 
           and vte.activo = 1
      -- param construccion
      left join av30_proceso.param_compuesto fco
            on fco.nombre = 'factor_comercial' 
           and fco.eac = pp.eac 
           and fco.activo = 1
      left join av30_proceso.param_compuesto fcc
            on fcc.nombre = 'factor_construccion' 
           and fcc.eac = pp.eac 
           and fcc.activo = 1
      left join av30_proceso.param_compuesto fdp
            on fdp.nombre = 'factor_depreciacion' 
           and fdp.eac = pp.eac 
           and fdp.activo = 1
      left join av30_proceso.param_compuesto fpi
            on fpi.nombre = 'factor_pisos' 
           and fpi.eac = pp.eac 
           and fpi.activo = 1
      left join av30_proceso.param_compuesto sca
            on sca.nombre = 'sin_coef_altura' 
           and sca.eac = pp.eac 
           and sca.activo = 1
      join av30_proceso.param_compuesto vco
            on vco.nombre = 'valor_construccion' 
           and vco.eac = pp.eac 
           and vco.activo = 1
      -- param predios
      left join av30_proceso.param_compuesto dam
            on dam.nombre = 'damnificado' 
           and dam.eac = pp.eac 
           and dam.activo = 1
      left join av30_proceso.param_compuesto dfl
            on dfl.nombre = 'dfl2' 
           and dfl.eac = pp.eac 
           and dfl.activo = 1
      left join av30_proceso.param_compuesto sne
            on sne.nombre = 'sne' 
           and sne.eac = pp.eac 
           and sne.activo = 1
      left join av30_proceso.param_compuesto tsc
            on tsc.nombre = 'tipo_sne_carta' 
           and tsc.eac = pp.eac 
           and tsc.activo = 1
      left join av30_proceso.param_compuesto ubi
            on ubi.nombre = 'ubicacion' 
           and ubi.eac = pp.eac 
           and ubi.activo = 1
      -- param giro
      left join av30_proceso.param_compuesto cex
            on cex.nombre = 'comuna_exenta' 
           and cex.eac = pp.eac 
           and cex.activo = 1
      left join av30_proceso.param_compuesto bam
            on bam.nombre = 'bam' 
           and bam.eac = pp.eac 
           and bam.activo = 1
      left join av30_proceso.param_compuesto sst
            on sst.nombre = 'sin_sobretasa' 
           and sst.eac = pp.eac 
           and sst.activo = 1
      join av30_proceso.param_compuesto tas
            on tas.nombre = 'tasa' 
           and tas.eac = pp.eac 
           and tas.activo = 1
     where pp.nombre = p_nombre_parametros;

    if coalesce(l_count_procesos, 0) = 0 then 
        signal sqlstate '45000'
           set message_text = 'no hay parametros con el nombre indicado!';
    end if;

    if l_count_procesos > 1 then 
        signal sqlstate '45000'
           set message_text = 'hay mas de una combinacion de parametros para el nombre indicado!';
    end if;

    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_param_proceso,
           tasa,
           -- param proceso
           id_param_factor_avaluo_global,
           -- param suelo
           id_param_factor_distancia_camino,
           id_param_valor_suelo,
           -- param terreno
           -- id_param_area_homogenea,
           id_param_datos_terreno_predio,
           id_param_datos_terreno_linea,
           id_param_factor_altura,
           id_param_factor_frente_fondo,
           id_param_factor_superficie,
           id_param_frente,
           id_param_valor_terreno,
           -- param construccion
           id_param_factor_comercial,
           id_param_factor_construccion,
           id_param_factor_depreciacion,
           id_param_factor_pisos,
           id_param_sin_coef_altura,
           id_param_valor_construccion,
           -- param predio
           id_param_damnificado,
           id_param_dfl2,
           id_param_sne,
           id_param_tipo_sne_carta,
           id_param_ubicacion,
           -- param giro
           id_param_comuna_exenta,
           id_param_tasa,
           id_param_bam,
           id_param_sin_sobretasa,
           -- otros
           id_catastro,
           id_avaluo,
           tipo,
           es_final,
           descripcion,
           fecha_proceso
           -- por ahora...
           -- moneda_construccion,
           -- moneda_terreno
    )
    select pp.eac,
           coalesce(l_simulacion, 0) + 1,
           pp.id,
           p_tasa,
           -- param proceso
           coalesce(fag.id_ref, fag.id),
           -- param suelo
           coalesce(fdc.id_ref, fdc.id),
           coalesce(vsu.id_ref, vsu.id),
           -- param terreno
           -- coalesce(aho.id_ref, aho.id),
           coalesce(dtp.id_ref, dtp.id),
           coalesce(dtl.id_ref, dtl.id),
           coalesce(fal.id_ref, fal.id),
           coalesce(fff.id_ref, fff.id),
           coalesce(fsu.id_ref, fsu.id),
           coalesce(frn.id_ref, frn.id),
           coalesce(vte.id_ref, vte.id),
           -- param construccion
           coalesce(fco.id_ref, fco.id), -- factor comercial
           coalesce(fcc.id_ref, fcc.id), -- factor construccion
           coalesce(fdp.id_ref, fdp.id), -- factor depreciacion
           coalesce(fpi.id_ref, fpi.id), -- factor pisos (coef construccion en altura)
           coalesce(sca.id_ref, sca.id), -- sin coef construccion en altura
           coalesce(vco.id_ref, vco.id), -- valores construccion
           -- param predio
           coalesce(dam.id_ref, dam.id),
           coalesce(dfl.id_ref, dfl.id),
           coalesce(sne.id_ref, sne.id),
           coalesce(tsc.id_ref, tsc.id),
           coalesce(ubi.id_ref, ubi.id),
           -- param giro
           coalesce(cex.id_ref, cex.id),
           coalesce(tas.id_ref, tas.id),
           coalesce(bam.id_ref, bam.id),
           coalesce(sst.id_ref, sst.id),
           -- otros
           l_id_catastro,
           -1, -- id_avaluo, se restablece luego con el id generado
           p_tipo_simulacion,
           0,  -- es_final
           p_descripcion,
           sysdate()
           -- por ahora
           -- pp.moneda_construccion,
           -- case when s.eac = '16' then 20241 else 20221 end -- cuando se estructuren los valores de terreno esto desaparecera
      from av30_proceso.param_proceso pp 
      left join av30_proceso.param_compuesto fag
            on fag.nombre = 'factor_avaluo_global' 
           and fag.eac = pp.eac 
           and fag.activo = 1
      -- param suelo
      left join av30_proceso.param_compuesto fdc
            on fdc.nombre = 'factor_distancia_camino' 
           and fdc.eac = pp.eac 
           and fdc.activo = 1
      left join av30_proceso.param_compuesto vsu
            on vsu.nombre = 'valor_suelo' 
           and vsu.eac = pp.eac 
           and vsu.activo = 1
      -- param terreno
      /*
      left join av30_proceso.param_compuesto aho
            on aho.nombre = 'area_homogenea' 
           and aho.eac = pp.eac 
           and aho.activo = 1
      */
      left join av30_proceso.param_compuesto dtp
            on dtp.nombre = 'datos_terreno_predio' 
           and dtp.eac = pp.eac 
           and dtp.activo = 1
      left join av30_proceso.param_compuesto dtl
            on dtl.nombre = 'datos_terreno_linea' 
           and dtl.eac = pp.eac 
           and dtl.activo = 1
      left join av30_proceso.param_compuesto fal
            on fal.nombre = 'factor_altura' 
           and fal.eac = pp.eac 
           and fal.activo = 1
      left join av30_proceso.param_compuesto fff
            on fff.nombre = 'factor_frente_fondo' 
           and fff.eac = pp.eac 
           and fff.activo = 1
      left join av30_proceso.param_compuesto fsu
            on fsu.nombre = 'factor_superficie' 
           and fsu.eac = pp.eac 
           and fsu.activo = 1
      left join av30_proceso.param_compuesto frn
            on frn.nombre = 'frente' 
           and frn.eac = pp.eac 
           and frn.activo = 1
      left join av30_proceso.param_compuesto vte
            on vte.nombre = 'valor_terreno' 
           and vte.eac = pp.eac 
           and vte.activo = 1
      -- param construccion
      left join av30_proceso.param_compuesto fco
            on fco.nombre = 'factor_comercial' 
           and fco.eac = pp.eac 
           and fco.activo = 1
      left join av30_proceso.param_compuesto fcc
            on fcc.nombre = 'factor_construccion' 
           and fcc.eac = pp.eac 
           and fcc.activo = 1
      left join av30_proceso.param_compuesto fdp
            on fdp.nombre = 'factor_depreciacion' 
           and fdp.eac = pp.eac 
           and fdp.activo = 1
      left join av30_proceso.param_compuesto fpi
            on fpi.nombre = 'factor_pisos' 
           and fpi.eac = pp.eac 
           and fpi.activo = 1
      left join av30_proceso.param_compuesto sca
            on sca.nombre = 'sin_coef_altura' 
           and sca.eac = pp.eac 
           and sca.activo = 1
      join av30_proceso.param_compuesto vco
            on vco.nombre = 'valor_construccion' 
           and vco.eac = pp.eac 
           and vco.activo = 1
      -- param predios
      left join av30_proceso.param_compuesto dam
            on dam.nombre = 'damnificado' 
           and dam.eac = pp.eac 
           and dam.activo = 1
      left join av30_proceso.param_compuesto dfl
            on dfl.nombre = 'dfl2' 
           and dfl.eac = pp.eac 
           and dfl.activo = 1
      left join av30_proceso.param_compuesto sne
            on sne.nombre = 'sne' 
           and sne.eac = pp.eac 
           and sne.activo = 1
      left join av30_proceso.param_compuesto tsc
            on tsc.nombre = 'tipo_sne_carta' 
           and tsc.eac = pp.eac 
           and tsc.activo = 1
      left join av30_proceso.param_compuesto ubi
            on ubi.nombre = 'ubicacion' 
           and ubi.eac = pp.eac 
           and ubi.activo = 1
      -- param giro
      left join av30_proceso.param_compuesto cex
            on cex.nombre = 'comuna_exenta' 
           and cex.eac = pp.eac 
           and cex.activo = 1
      left join av30_proceso.param_compuesto bam
            on bam.nombre = 'bam' 
           and bam.eac = pp.eac 
           and bam.activo = 1
      left join av30_proceso.param_compuesto sst
            on sst.nombre = 'sin_sobretasa' 
           and sst.eac = pp.eac 
           and sst.activo = 1
      join av30_proceso.param_compuesto tas
            on tas.nombre = 'tasa' 
           and tas.eac = pp.eac 
           and tas.activo = 1
     where pp.nombre = p_nombre_parametros;

    -- id_avaluo <- id_proceso (al calcular solo giro, esto puede modificarse, posteriormente)
    set p_id_proceso := last_insert_id();
    update av30_proceso.proceso
       set id_avaluo = id
     where id = p_id_proceso
       and id_avaluo = -1;

    -- TODO: llevar esto a procedimiento
    -- set simulacion 0 si corresponde
    update av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
           and pp.es_simulacion0 = 1
      left join av30_proceso.proceso s0 
            on s0.tipo = 'simulacion'
           and s0.eac = s.eac
           and s0.simulacion = 0
       set s.simulacion = 0
     where s.id = p_id_proceso
       and s0.id is null;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_copia_proceso(
    p_id_proceso int,
    p_mantiene_id_avaluo int,
    out p_id_proceso_creado int
) modifies sql data
begin
    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_param_proceso,
           tasa,
           tasa_baja,
           monto_exencion_base,
           monto_exencion_ext,
           id_param_factor_avaluo_global,
           id_param_factor_distancia_camino,
           id_param_valor_suelo,
           -- id_param_area_homogenea,
           id_param_datos_terreno_predio,
           id_param_datos_terreno_linea,
           id_param_factor_altura,
           id_param_factor_frente_fondo,
           id_param_factor_superficie,
           id_param_frente,
           id_param_valor_terreno,
           id_param_factor_comercial,
           id_param_factor_construccion,
           id_param_factor_depreciacion,
           id_param_factor_pisos,
           id_param_valor_construccion,
           id_param_damnificado,
           id_param_dfl2,
           id_param_sne,
           id_param_tipo_sne_carta,
           id_param_ubicacion,
           id_param_comuna_exenta,
           id_param_tasa,
           id_param_bam,
           id_param_sin_sobretasa,
           id_catastro,
           id_avaluo,
           id_test_base,
           id_test,
           tipo,
           es_final,
           descripcion,
           fecha_proceso
    )
    select s.eac,
           (select max(p.simulacion) + 1
              from av30_proceso.proceso p
             where p.eac = s.eac
               and p.tipo = s.tipo
               and p.simulacion < 1000) simulacion,
           s.id_param_proceso,
           s.tasa,
           s.tasa_baja,
           s.monto_exencion_base,
           s.monto_exencion_ext,
           s.id_param_factor_avaluo_global,
           s.id_param_factor_distancia_camino,
           s.id_param_valor_suelo,
           -- s.id_param_area_homogenea,
           s.id_param_datos_terreno_predio,
           s.id_param_datos_terreno_linea,
           s.id_param_factor_altura,
           s.id_param_factor_frente_fondo,
           s.id_param_factor_superficie,
           s.id_param_frente,
           s.id_param_valor_terreno,
           s.id_param_factor_comercial,
           s.id_param_factor_construccion,
           s.id_param_factor_depreciacion,
           s.id_param_factor_pisos,
           s.id_param_valor_construccion,
           s.id_param_damnificado,
           s.id_param_dfl2,
           s.id_param_sne,
           s.id_param_tipo_sne_carta,
           s.id_param_ubicacion,
           s.id_param_comuna_exenta,
           s.id_param_tasa,
           s.id_param_bam,
           s.id_param_sin_sobretasa,
           s.id_catastro,
           s.id_avaluo,
           s.id_test_base,
           s.id_test,
           s.tipo,
           s.es_final,
           s.descripcion,
           sysdate()
      from av30_proceso.proceso s
     where s.id = p_id_proceso;

    set p_id_proceso_creado := last_insert_id();

    if coalesce(p_mantiene_id_avaluo, 0) = 0 then
        update av30_proceso.proceso
           set id_avaluo = p_id_proceso_creado
         where id = p_id_proceso_creado;
    end if;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_procesa(
    p_id_proceso int,
    p_rol varchar(15)
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from av30_general.comuna_proceso
      order by 1;
    declare continue handler for not found set l_done = true;

    start transaction;
    call avaluo30.inicia_tarea(p_id_proceso, '0', 'sim_procesa');
    call completa_predios_sne(p_id_proceso);
    commit;

    open l_cur_comuna;
    predios_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave predios_loop;
        end if;

        start transaction;
        -- insert datos desde catastro
        call avaluo30.reav_ins_predios(p_id_proceso, l_cod_comuna, p_rol);
        commit;
    end loop;
    close l_cur_comuna;
    set l_done := false;

    -- ciclo por comuna
    open l_cur_comuna;
    comuna_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        start transaction;
        -- insert datos desde catastro
        call avaluo30.reav_ins_lineas(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    close l_cur_comuna;

    start transaction;
    call avaluo30.reav_procesa(p_id_proceso);
    commit;

    start transaction;
    call avaluo30.cierra_tarea(p_id_proceso, '0', 'sim_procesa');
    commit;
end;
//

delimiter ;
