delimiter ;
drop procedure if exists avaluo30.cat_calcula_avaluo_exento;
drop procedure if exists avaluo30.cat_calcula_avaluo_exento_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_avaluo_exento_pais(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        -- call avaluo30.cat_calcula_exencion_linea(          p_id_catastro, l_cod_comuna);
        -- call avaluo30.cat_calcula_exencion_destino(        p_id_catastro, l_cod_comuna);
        -- call avaluo30.cat_calcula_exencion_factor_dfl2_500(p_id_catastro, l_cod_comuna);
        -- call avaluo30.cat_calcula_exencion_factor(         p_id_catastro, l_cod_comuna);
        -- call avaluo30.cat_calcula_exencion_partes(         p_id_catastro, l_cod_comuna);
        -- call avaluo30.cat_calcula_exencion_plena(          p_id_catastro, l_cod_comuna);
        call avaluo30.cat_calcula_avaluo_exento(           p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_avaluo_exento(
    p_id_catastro int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_avaluo_exento') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_avaluo_exento');

    insert into av30_catastro_ext.predio_avaluo_exento(
           id_catastro,
           rol,
           avaluo_exento,
           avaluo_exento_comuna,
           -- avaluo_exento_linea,  -- 
           avaluo_exento_destino,
           avaluo_exento_factor,
           avaluo_exento_partes,
           avaluo_exento_plenos_derechos)
    select c.id,
           p.rol,
           least( -- asegura que el avaluo exento no supere el avaluo,
                  -- lo que puede ocurrir con el avaluo exento de lineas,
                  -- debido a diferencias en el redondeo (factor rebaja camino
                  -- se aplica sobre la suma, en cambio las exenciones de las lineas
                  -- se aplican sobre cada linea)
               greatest(
                   case when ce.cod_comuna is null then 0 else p.avaluo end,
                   coalesce(ed.avaluo_exento,  0),
                   coalesce(ef.avaluo_exento,  0),
                   -- coalesce(el.avaluo_exento,  0),
                   coalesce(epa.avaluo_exento, 0),
                   coalesce(epd.avaluo_exento, 0)),
               p.avaluo 
           ),
           -- exencion comuna
           case when ce.cod_comuna is null then 0 else p.avaluo end,
           -- el.avaluo_exento,
           ed.avaluo_exento,
           ef.avaluo_exento,
           epa.avaluo_exento,
           epd.avaluo_exento
      from av30_catastro.catastro c
      left join av30_proceso.param_compuesto pce
            on pce.eac = c.eac
           and pce.nombre = 'comuna_exenta'
           and pce.activo = 1      
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna
      left join av30_param_giro.comuna_exenta ce
            on ce.id_param = coalesce(pce.id_ref, pce.id)
           and ce.cod_comuna = p.cod_comuna
      -- TODO: activar predio_exencion_linea, para que quede operativo en reavaluo agricola
      -- left join av30_catastro_ext.predio_exencion_linea el
      --       on el.id_catastro = c.id
      --      and el.rol = p.rol 
      left join av30_catastro_ext.predio_exencion_destino ed
            on ed.id_catastro = c.id
           and ed.rol = p.rol 
      left join av30_catastro_ext.predio_exencion_factor ef
            on ef.id_catastro = c.id
           and ef.rol = p.rol 
      left join av30_catastro_ext.predio_exencion_partes epa
            on epa.id_catastro = c.id
           and epa.rol = p.rol 
      left join av30_catastro_ext.predio_exencion_plena epd
            on epd.id_catastro = c.id
           and epd.rol = p.rol 
     where c.id = p_id_catastro
       and greatest(
             case when ce.cod_comuna is null then 0 else p.avaluo end,
             coalesce(ed.avaluo_exento,  0),
             coalesce(ef.avaluo_exento,  0),
             -- coalesce(el.avaluo_exento,  0),
             coalesce(epa.avaluo_exento, 0),
             coalesce(epd.avaluo_exento, 0)
           ) > 0;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_avaluo_exento');   
end;
//

delimiter ;
