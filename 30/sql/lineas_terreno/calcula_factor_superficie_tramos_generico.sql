use avaluo30;

delimiter ;

drop procedure if exists avaluo30.calcula_factor_superficie_tramos_generico;
drop procedure if exists avaluo30.calcula_factor_superficie_tramos_generico_comuna;
drop procedure if exists avaluo30.calcula_factor_superficie_tramos_generico_todo;
drop function if exists avaluo30.factor_superficie_tramos;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_superficie_tramos_generico_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_gen') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_gen');

    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'SUPER') = 'tramos_generica' then
        insert into av30_simulacion.linea_factor (
               id_proceso,
               rol,
               tipo,
               num_linea,
               cod_factor,
               factor_calc)
        select s.id,
               pre.rol,
               lin.tipo,
               lin.num_linea,
               'SUPER',
               round(fsu.suma / pre.superficie_agregada, 2)
          from av30_proceso.proceso s
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
               and pre.cod_comuna = p_cod_comuna 
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id_avaluo
               and lin.rol = pre.rol
               and lin.tipo_terreno = 1
          join (select p.rol,
                       ls.num_linea,
                       sum(f.factor *
                           (least(coalesce(f.hasta * vt.superficie_maxima, p.superficie_agregada), -- coalesce para tramos sin cota superior definida, se toma toda la superficie agregada
                                  p.superficie_agregada                                            -- least para tramos en que la cota superior es mayor a la superficie agregada
                                 ) -                                                               --     (tramo superior), se toma la superficie agregada
                            f.desde * vt.superficie_maxima                                         -- se resta la cota inferior del tramo, para obtener la superficie
                           )) as suma
                  from av30_proceso.proceso s
                  join av30_catastro.predio p
                        on p.id_catastro = s.id_catastro
                       and p.cod_comuna = p_cod_comuna 
                       and p.tipo != 'BC'
                       and coalesce(p.tiene_bien_comun, 0) = 0
                  join av30_simulacion.linea ls
                        on ls.id_proceso = s.id_avaluo
                       and ls.rol = p.rol
                       and ls.tipo_terreno = 1
                  join av30_param_terreno.valor_terreno vt 
                        on vt.id_param = s.id_param_valor_terreno 
                       and vt.cod_comuna = p.cod_comuna
                       and vt.cod_ah = ls.cod_ah 
                  join av30_param_terreno.factor_superficie_tramos f
                        on f.id_param = s.id_param_factor_superficie
                       and f.desde <= p.superficie_agregada / vt.superficie_maxima 
                 where s.id = p_id_proceso
                 group by p.rol, 
                       ls.num_linea) fsu
                on fsu.rol = pre.rol
               and fsu.num_linea = lin.num_linea
         where s.id = p_id_proceso
           and round(fsu.suma / pre.superficie_agregada, 2) <> 1;
    end if;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_gen');
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_superficie_tramos_generico_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'SUPER') = 'tramos_generica' then
        insert into av30_simulacion.linea_factor (
               id_proceso,
               rol,
               tipo,
               num_linea,
               cod_factor,
               factor_calc)
        select s.id,
               pre.rol,
               lin.tipo,
               lin.num_linea,
               'SUPER',
               round(fsu.suma / pre.superficie_agregada, 2)
          from av30_proceso.proceso s
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id_avaluo
               and lin.rol = pre.rol
               and lin.tipo_terreno = 1
          join (select p.rol,
                       ls.num_linea,
                       sum(f.factor *
                           (least(coalesce(f.hasta * vt.superficie_maxima, p.superficie_agregada), p.superficie_agregada) -
                            f.desde * vt.superficie_maxima)) as suma
                  from av30_proceso.proceso s
                  join av30_catastro.predio p
                        on p.id_catastro = s.id_catastro
                       and p.tipo != 'BC'
                       and coalesce(p.tiene_bien_comun, 0) = 0
                  join av30_simulacion.linea ls
                        on ls.id_proceso = s.id_avaluo
                       and ls.rol = p.rol
                       and ls.tipo_terreno = 1
                  join av30_param_terreno.valor_terreno vt 
                        on vt.id_param = s.id_param_valor_terreno 
                       and vt.cod_comuna = p.cod_comuna
                       and vt.cod_ah = ls.cod_ah 
                  join av30_param_terreno.factor_superficie_tramos f
                        on f.id_param = s.id_param_factor_superficie
                       and f.desde <= p.superficie_agregada / vt.superficie_maxima 
                 where s.id = p_id_proceso
                 group by p.rol, 
                       ls.num_linea) fsu
                on fsu.rol = pre.rol
               and fsu.num_linea = lin.num_linea
         where s.id = p_id_proceso
           and round(fsu.suma / pre.superficie_agregada, 2) <> 1;
    end if;
end;
//

delimiter ;
