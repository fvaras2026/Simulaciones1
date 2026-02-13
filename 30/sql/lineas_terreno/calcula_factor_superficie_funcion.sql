use avaluo30;

delimiter ;

-- TODO: eliminar estos 2 drop
drop procedure if exists avaluo30.calcula_factor_superficie;
drop procedure if exists avaluo30.calcula_factor_superficie_todo;

drop procedure if exists avaluo30.calcula_factor_superficie_funcion;
drop procedure if exists avaluo30.calcula_factor_superficie_funcion_todo;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_superficie_funcion(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_funcion') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_superficie_funcion');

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
      join av30_proceso.eac eac
            on eac.eac = case when pp.es_simulacion0 = 0 then pp.eac else pre.eac_base end
      join av30_proceso.uso_coeficiente uc 
            on uc.coeficiente = 'SUPER' 
           and uc.serie in ('*', eac.serie)
           and uc.detalle in ('*', eac.detalle)
           and uc.vers = 'funcion'
           and eac.ano between coalesce(uc.ano_inicio, 0) and coalesce(uc.ano_fin, 3000) 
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
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join av30_proceso.eac eac
            on eac.eac = case when pp.es_simulacion0 = 0 then pp.eac else pre.eac_base end
      join av30_proceso.uso_coeficiente uc 
            on uc.coeficiente = 'SUPER' 
           and uc.serie in ('*', eac.serie)
           and uc.detalle in ('*', eac.detalle)
           and uc.vers = 'funcion'
           and eac.ano between coalesce(uc.ano_inicio, 0) and coalesce(uc.ano_fin, 3000) 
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
end;
//

delimiter ;
