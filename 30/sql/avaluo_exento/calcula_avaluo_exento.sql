use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_exento;
drop procedure if exists avaluo30.calcula_avaluo_exento_comuna;
drop procedure if exists avaluo30.calcula_avaluo_exento_pais;
drop procedure if exists avaluo30.calcula_avaluo_exento_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_exento_pais(
    p_id_proceso int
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

        call avaluo30.calcula_exencion_linea_comuna(          p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_destino_comuna(        p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_factor_dfl2_500_comuna(p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_factor_comuna(         p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_hijos_comuna(          p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_exencion_plenos_derechos_comuna(p_id_proceso, l_cod_comuna);
        call avaluo30.calcula_avaluo_exento_comuna(           p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_exento_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento');

    insert into av30_simulacion.predio_avaluo_exento(
           id_proceso,
           rol,
           avaluo_exento,
           avaluo_exento_comuna,
           avaluo_exento_linea,
           avaluo_exento_destino,
           avaluo_exento_factor,
           avaluo_exento_partes,
           avaluo_exento_plenos_derechos)

    select s.id,
           p.rol,

           least( -- asegura que el avaluo exento no supere el avaluo,
                  -- lo que puede ocurrir con el avaluo exento de lineas,
                  -- debido a diferencias en el redondeo (factor rebaja camino
                  -- se aplica sobre la suma, en cambio las exenciones de las lineas
                  -- se aplican sobre cada linea)
               greatest(
                   case when ce.cod_comuna is null then 0 else a.avaluo end,
                   coalesce(ed.avaluo_exento,  0),
                   coalesce(ef.avaluo_exento,  0),
                   coalesce(el.avaluo_exento,  0),
                   coalesce(epa.avaluo_exento, 0),
                   coalesce(epd.avaluo_exento, 0)),
               a.avaluo 
           ),

           -- exencion comuna
           case when ce.cod_comuna is null then 0 else a.avaluo end,
           el.avaluo_exento,
           ed.avaluo_exento,
           ef.avaluo_exento,
           epa.avaluo_exento,
           epd.avaluo_exento
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = p_id_proceso
           and a.rol = p.rol
      left join av30_param_giro.comuna_exenta ce
            on ce.id_param = s.id_param_comuna_exenta
           and ce.cod_comuna = p.cod_comuna
      left join av30_simulacion.predio_exencion_linea el
            on el.id_proceso = p_id_proceso
           and el.rol = p.rol 
      left join av30_simulacion.predio_exencion_destino ed
            on ed.id_proceso = p_id_proceso
           and ed.rol = p.rol 
      left join av30_simulacion.predio_exencion_factor ef
            on ef.id_proceso = p_id_proceso
           and ef.rol = p.rol 
      left join av30_simulacion.predio_exencion_partes epa
            on epa.id_proceso = p_id_proceso
           and epa.rol = p.rol 
      left join av30_simulacion.predio_exencion_plena epd
            on epd.id_proceso = p_id_proceso
           and epd.rol = p.rol 
     where s.id = p_id_proceso
       and greatest(
             case when ce.cod_comuna is null then 0 else a.avaluo end,
             coalesce(ed.avaluo_exento,  0),
             coalesce(ef.avaluo_exento,  0),
             coalesce(el.avaluo_exento,  0),
             coalesce(epa.avaluo_exento, 0),
             coalesce(epd.avaluo_exento, 0)
           ) > 0;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_exento');   
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_exento_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_simulacion.predio_avaluo_exento(
           id_proceso,
           rol,
           avaluo_exento,
           avaluo_exento_comuna,
           avaluo_exento_linea,
           avaluo_exento_destino,
           avaluo_exento_factor,
           avaluo_exento_partes,
           avaluo_exento_plenos_derechos)

    select s.id,
           p.rol,

           least( -- asegura que el avaluo exento no supere el avaluo,
                  -- lo que puede ocurrir con el avaluo exento de lineas,
                  -- debido a diferencias en el redondeo (factor rebaja camino
                  -- se aplica sobre la suma, en cambio las exenciones de las lineas
                  -- se aplican sobre cada linea)
               greatest(
                   case when ce.cod_comuna is null then 0 else a.avaluo end,
                   coalesce(ed.avaluo_exento,  0),
                   coalesce(ef.avaluo_exento,  0),
                   coalesce(el.avaluo_exento,  0),
                   coalesce(epa.avaluo_exento, 0),
                   coalesce(epd.avaluo_exento, 0)),
               a.avaluo 
           ),

           -- exencion comuna
           case when ce.cod_comuna is null then 0 else a.avaluo end,
           el.avaluo_exento,
           ed.avaluo_exento,
           ef.avaluo_exento,
           epa.avaluo_exento,
           epd.avaluo_exento
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = p_id_proceso
           and a.rol = p.rol
      left join av30_param_giro.comuna_exenta ce
            on ce.id_param = s.id_param_comuna_exenta
           and ce.cod_comuna = p.cod_comuna
      left join av30_simulacion.predio_exencion_linea el
            on el.id_proceso = p_id_proceso
           and el.rol = p.rol 
      left join av30_simulacion.predio_exencion_destino ed
            on ed.id_proceso = p_id_proceso
           and ed.rol = p.rol 
      left join av30_simulacion.predio_exencion_factor ef
            on ef.id_proceso = p_id_proceso
           and ef.rol = p.rol 
      left join av30_simulacion.predio_exencion_partes epa
            on epa.id_proceso = p_id_proceso
           and epa.rol = p.rol 
      left join av30_simulacion.predio_exencion_plena epd
            on epd.id_proceso = p_id_proceso
           and epd.rol = p.rol 
     where s.id = p_id_proceso
       and greatest(
             case when ce.cod_comuna is null then 0 else a.avaluo end,
             coalesce(ed.avaluo_exento,  0),
             coalesce(ef.avaluo_exento,  0),
             coalesce(el.avaluo_exento,  0),
             coalesce(epa.avaluo_exento, 0),
             coalesce(epd.avaluo_exento, 0)
           ) > 0;
end;
//

delimiter ;
