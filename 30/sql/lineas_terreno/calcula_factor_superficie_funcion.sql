use avaluo30;

delimiter ;

-- TODO: eliminar estos 2 drop
drop procedure if exists avaluo30.calcula_factor_superficie;
drop procedure if exists avaluo30.calcula_factor_superficie_todo;

drop procedure if exists avaluo30.calcula_factor_superficie_funcion;
drop procedure if exists avaluo30.calcula_factor_superficie_funcion_comuna;
drop procedure if exists avaluo30.calcula_factor_superficie_funcion_todo;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_superficie_funcion_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_funcion') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_funcion');

    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'SUPER') = 'funcion' then
        /*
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
               greatest(round(power(pre.superficie_agregada / v.superficie_maxima, pp.exponente_calculo_coef_superficie), 2), 
                        coalesce(pp.min_coef_superficie, 0))
          from av30_proceso.proceso s
          join av30_proceso.param_proceso pp
                on pp.id = s.id_param_proceso
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
               and pre.cod_comuna = p_cod_comuna 
               and pre.tipo != 'BC'
               and pre.tiene_bien_comun is null
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id_avaluo
               and lin.rol = pre.rol
               and lin.tipo_terreno = 1
          join av30_param_terreno.valor_terreno v
                on v.id_param = s.id_param_valor_terreno
               and v.cod_comuna = pre.cod_comuna
               and v.cod_ah = lin.cod_ah
               and v.superficie_maxima < pre.superficie_agregada
               and v.superficie_maxima > 0
         where s.id = p_id_proceso;
         */

        insert into av30_simulacion.linea_factor (
               id_proceso,
               rol,
               tipo,
               num_linea,
               cod_factor,
               factor_calc)
        select t.id,
               t.rol,
               t.tipo,
               t.num_linea,
               'SUPER',
               -- manejo progresivo: el factor aplica a la parte de la superficie que excede la superficie maxima
               -- round(t.factor + t.superficie_maxima / t.superficie_agregada * (1 - t.factor), 2)
               -- sin manejo progresivo
               round(t.factor, 2)
          from (
        select s.id,
               lin.rol,
               lin.tipo,
               lin.num_linea,
               v.superficie_maxima,
               pre.superficie_agregada,
               greatest(
                   coalesce(pc.valor_minimo, 0), 
                   coalesce(fd.base, fdd.base)
                   + (1 - coalesce(fd.base, fdd.base)) 
                     * power(pre.superficie_agregada / v.superficie_maxima, coalesce(fd.exponente, fdd.exponente))
               ) as factor
          from av30_proceso.proceso s
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
               and pre.cod_comuna = p_cod_comuna 
               and pre.tipo != 'BC'
               and coalesce(pre.tiene_bien_comun, 0) = 0
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id_avaluo
               and lin.rol = pre.rol
               and lin.tipo_terreno = 1
          join av30_param_terreno.valor_terreno v
                on v.id_param = s.id_param_valor_terreno
               and v.cod_comuna = pre.cod_comuna
               and v.cod_ah = lin.cod_ah
               and v.superficie_maxima < pre.superficie_agregada
               and v.superficie_maxima > 0
          join av30_proceso.param_compuesto pc
                on pc.id = s.id_param_factor_superficie
          left join av30_param_terreno.factor_superficie_funcion fd
                on fd.id_param = s.id_param_factor_superficie
               and fd.cod_destino = pre.cod_destino 
          left join av30_param_terreno.factor_superficie_funcion fdd
                on fdd.id_param = s.id_param_factor_superficie
               and fdd.cod_destino = '*' 
         where s.id = p_id_proceso
           and (fd.id_param is not null or fdd.id_param is not null)
        ) t
       -- manejo progresivo: el factor aplica a la parte de la superficie que excede la superficie maxima
       -- where round(t.factor + t.superficie_maxima / t.superficie_agregada * (1 - t.factor), 2) <> 1;
       -- sin manejo progresivo
       where round(t.factor, 2) <> 1;
    end if; 

    call avaluo30.cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_funcion');
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_superficie_funcion_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'SUPER') = 'funcion' then
        insert into av30_simulacion.linea_factor (
               id_proceso,
               rol,
               tipo,
               num_linea,
               cod_factor,
               factor_calc)
        select t.id,
               t.rol,
               t.tipo,
               t.num_linea,
               'SUPER',
               -- manejo progresivo: el factor aplica a la parte de la superficie que excede la superficie maxima
               -- round(t.factor + t.superficie_maxima / t.superficie_agregada * (1 - t.factor), 2)
               -- sin manejo progresivo
               round(t.factor, 2)
          from (
        select s.id,
               lin.rol,
               lin.tipo,
               lin.num_linea,
               v.superficie_maxima,
               pre.superficie_agregada,
               greatest(
                   coalesce(pc.valor_minimo, 0), 
                   coalesce(fd.base, fdd.base)
                   + (1 - coalesce(fd.base, fdd.base)) 
                     * power(pre.superficie_agregada / v.superficie_maxima, coalesce(fd.exponente, fdd.exponente))
               ) as factor
          from av30_proceso.proceso s
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
               and pre.tipo != 'BC'
               and coalesce(pre.tiene_bien_comun, 0) = 0
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id_avaluo
               and lin.rol = pre.rol
               and lin.tipo_terreno = 1
          join av30_param_terreno.valor_terreno v
                on v.id_param = s.id_param_valor_terreno
               and v.cod_comuna = pre.cod_comuna
               and v.cod_ah = lin.cod_ah
               and v.superficie_maxima < pre.superficie_agregada
               and v.superficie_maxima > 0
          join av30_proceso.param_compuesto pc
                on pc.id = s.id_param_factor_superficie
          left join av30_param_terreno.factor_superficie_funcion fd
                on fd.id_param = s.id_param_factor_superficie
               and fd.cod_destino = pre.cod_destino 
          left join av30_param_terreno.factor_superficie_funcion fdd
                on fdd.id_param = s.id_param_factor_superficie
               and fdd.cod_destino = '*' 
         where s.id = p_id_proceso
           and (fd.id_param is not null or fdd.id_param is not null)
        ) t
       -- manejo progresivo: el factor aplica a la parte de la superficie que excede la superficie maxima
       -- where round(t.factor + t.superficie_maxima / t.superficie_agregada * (1 - t.factor), 2) <> 1;
       -- sin manejo progresivo
       where round(t.factor, 2) <> 1;
    end if;
end;
//

delimiter ;
