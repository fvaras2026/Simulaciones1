use avaluo30;

delimiter ;

-- eliminar estos 3 drop
drop procedure if exists avaluo30.calcula_factor_superficie;
drop procedure if exists avaluo30.calcula_factor_superficie_todo;
drop function if exists avaluo30.factor_superficie;

drop procedure if exists avaluo30.calcula_factor_superficie_pais;
drop procedure if exists avaluo30.calcula_factor_superficie_tramos;
drop procedure if exists avaluo30.calcula_factor_superficie_tramos_comuna;
drop procedure if exists avaluo30.calcula_factor_superficie_tramos_todo;
drop function if exists avaluo30.factor_superficie_tramos;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_superficie_pais(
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

        call calcula_factor_superficie_tramos_comuna(p_id_proceso, l_cod_comuna);
        call calcula_factor_superficie_funcion_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_superficie_tramos_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula factor de superficie, SIM_LINEA.FACTOR_SUPERFICIE (default 1)
    -- si SIM_PREDIO.SUPERFICIE > COMUNA_AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --     SIM_LINEA.FACTOR_SUPERFICIE = 1 + (1 - C) * (R - S) / (FR * R + S), donde
    --         C  = SIMULACION.FACTOR_PC
    --         FR = SIMULACION.FACTOR_R
    --         R  = AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --         S  = SIM_PREDIO.SUPERFICIE
    -- si hay match con tabla FACTOR_SUPERFICIE (FS) se sobre-escribe SIM_LINEA.FACTOR_SUPERFICIE (logica de calculo pág 28):
    --     FACTOR_SUPERFICIE = suma(FS.FACTOR * (min(FS.SUPERFICIE_HASTA, SIM_PREDIO.SUPERFICIE) - FS.SUPERFICIE_DESDE + 1)) / SIM_PREDIO.SUPERFICIE
    -- (el ultimo bloque de la tabla debe tener superficie null)
    
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie');

    -- formula general, obsoleta:
    -- lin.factor_superficie_general = 1 + (1 - C) * (R - S) / (FR * R + S)
    /*
    update sim_linea lin
      join sim_predio pre
            on pre.id_proceso = p_id_proceso
           and pre.rol = lin.rol
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join area_homogenea aho
            on aho.id_proceso = p_id_proceso
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
      join simulacion sim
            on sim.id = p_id_proceso
       set lin.factor_superficie_general = round(1
                                                 + (1 - sim.factor_pc)
                                                 * (aho.superficie_maxima - pre.superficie_agregada)
                                                 / (sim.factor_r * aho.superficie_maxima + pre.superficie_agregada),
                                                 2)
     where lin.id_proceso = p_id_proceso
       and lin.tipo_terreno = 1
       and pre.superficie_agregada > aho.superficie_maxima;
    
    insert into log(id_proceso, texto) values(p_id_proceso, 'calcula_factor_superficie() udate 3/4 finalizado');
    commit;
    */

    -- lin.factor_superficie_particular = sum(factor * (min(superficie_hasta, predio.superficie) - superficie_desde + 1)) / predio.superficie
    -- TODO: chequear que la superficie no tenga decimales (si tuviese, los límites de los rangos
    -- deberian coincidir, y habria que usar condicion: min < superficie <= max)

    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'SUPER') = 'tramos' then
        insert into av30_simulacion.linea_factor (
               id_proceso,
               rol,
               tipo,
               num_linea,
               cod_factor,
               factor_calc)
        select s.id,
               lin.rol,
               lin.tipo,
               lin.num_linea,
               'SUPER',
               round(fsu.suma / pre.superficie_agregada, 2)
          from av30_proceso.proceso s
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id_avaluo
               and lin.tipo_terreno = 1
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
               and pre.cod_comuna = p_cod_comuna 
               and pre.rol = lin.rol
               and pre.tipo != 'BC'
               and coalesce(pre.tiene_bien_comun, 0) = 0
          join (select l.rol,
                       l.num_linea,
                       sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
                  from av30_proceso.proceso s
                  join av30_simulacion.linea l
                        on l.id_proceso = s.id_avaluo
                       and l.tipo_terreno = 1
                  join av30_catastro.predio p
                        on p.id_catastro = s.id_catastro
                       and p.cod_comuna = p_cod_comuna 
                       and p.rol = l.rol
                  join av30_param_terreno.factor_superficie f
                        -- on f.id_proceso = s.id_avaluo
                        on f.id_param = s.id_param_factor_superficie
                       and f.cod_comuna = p.cod_comuna
                       and f.cod_ah = l.cod_ah
                       and f.superficie_desde <= p.superficie_agregada
                 where s.id = p_id_proceso
                 group by l.rol, 
                       l.num_linea) fsu
                on fsu.rol = lin.rol
               and fsu.num_linea = lin.num_linea
         where s.id = p_id_proceso
           and round(fsu.suma / pre.superficie_agregada, 2) <> 1;
    end if;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie');
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_superficie_tramos_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'SUPER') = 'tramos' then
        insert into av30_simulacion.linea_factor (
               id_proceso,
               rol,
               tipo,
               num_linea,
               cod_factor,
               factor_calc)
        select s.id,
               lin.rol,
               lin.tipo,
               lin.num_linea,
               'SUPER',
               round(fsu.suma / pre.superficie_agregada, 2)
          from av30_proceso.proceso s
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id_avaluo
               and lin.tipo_terreno = 1
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
               and pre.rol = lin.rol
               and pre.tipo != 'BC'
               and coalesce(pre.tiene_bien_comun, 0) = 0
          join (select l.rol,
                       l.num_linea,
                       sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
                  from av30_proceso.proceso s
                  join av30_simulacion.linea l
                        on l.id_proceso = s.id_avaluo
                       and l.tipo_terreno = 1
                  join av30_catastro.predio p
                        on p.id_catastro = s.id_catastro
                       and p.rol = l.rol
                  join av30_param_terreno.factor_superficie f
                        on f.id_param = s.id_param_factor_superficie
                       and f.cod_comuna = p.cod_comuna
                       and f.cod_ah = l.cod_ah
                       and f.superficie_desde <= p.superficie_agregada
                 where s.id = p_id_proceso
                 group by l.rol, 
                       l.num_linea) fsu
                on fsu.rol = lin.rol
               and fsu.num_linea = lin.num_linea
         where s.id = p_id_proceso
           and round(fsu.suma / pre.superficie_agregada, 2) <> 1;
    end if;
end;
//

create 
-- definer = jnavarro 
function factor_superficie_tramos(
    p_id_proceso int,
    p_rol varchar(15),
    p_num_linea int
) returns decimal(5,2) deterministic
begin
    declare l_factor decimal(5,2);

/*
    select fsu.suma / pre.superficie_agregada
      into l_factor
      from linea lin
      join predio pre
            on pre.id_proceso = p_id_proceso
           and pre.rol = p_rol
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join area_homogenea aho
            on aho.id_proceso = p_id_proceso
           and aho.cod_comuna = pre.cod_comuna
           and aho.cod_ah = lin.cod_ah
      join (select l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
              from linea l
              join predio p
                    on p.id_proceso = p_id_proceso
                   and p.rol = p_rol
              join factor_superficie f
                    on f.id_proceso = p_id_proceso
                   and f.cod_comuna = p.cod_comuna
                   and f.cod_ah = l.cod_ah
                   and f.superficie_desde <= p.superficie_agregada
             where l.id_proceso = p_id_proceso
               and l.rol = p_rol
               and l.tipo_terreno = 1
             group by l.num_linea) fsu
            on fsu.num_linea = lin.num_linea
     where lin.id_proceso = p_id_proceso
       and lin.rol = p_rol
       and lin.tipo_terreno = 1
       -- and pre.superficie_agregada > aho.superficie_maxima
       ;
*/

    select round(fsu.suma / pre.superficie_agregada, 2)
      into l_factor
      from av30_proceso.proceso s
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id_avaluo
           and lin.rol = p_rol
           and lin.tipo_terreno = 1
           and lin.num_linea = p_num_linea
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join (select l.rol,
                   l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
              from av30_proceso.proceso s
              join av30_simulacion.linea l
                    on l.id_proceso = s.id_avaluo
                   and l.rol = p_rol
                   and l.tipo_terreno = 1
                   and l.num_linea = p_num_linea
              join av30_catastro.predio p
                    on p.id_catastro = s.id_catastro
                   and p.rol = l.rol
              join av30_param_terreno.factor_superficie f
                    -- on f.id_proceso = s.id_avaluo
                    on f.id_param = s.id_param_factor_superficie
                   and f.cod_comuna = p.cod_comuna
                   and f.cod_ah = l.cod_ah
                   and f.superficie_desde <= p.superficie_agregada
             where s.id = p_id_proceso
             group by l.rol, 
                   l.num_linea) fsu
            on fsu.rol = lin.rol
           and fsu.num_linea = lin.num_linea
     where s.id = p_id_proceso;

    return l_factor;
end;
//

delimiter ;
