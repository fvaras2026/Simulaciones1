delimiter ;

drop procedure if exists avaluo30.registra_tasas_eac;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.registra_tasas_eac(
    p_eac varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, '0', 'registra_tasas_eac') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'registra_tasas_eac');

    -- elimina data existente si hubiese
    delete from av30_proceso.tasas 
     where eac = p_eac;

    -- tasas de comunas exentas
    insert into av30_proceso.tasas(
           eac,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1)
    select t.eac,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           t.avaluo_desde,
           t.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_proceso.tasa t
            on t.eac = p_eac
           and t.cod_comuna = c.codigo
           and t.cod_destino is null;

    -- tasas de destinos particulares
    insert into av30_proceso.tasas(
           eac,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2)
    select t1.eac,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa,
           t2.avaluo_desde,
           t2.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_proceso.tasa t1
            on t1.eac = p_eac
           and t1.cod_destino = d.codigo
           and t1.cod_comuna is null
           and t1.tasa > 0
           and (coalesce(t1.cod_destino, '_') <> 'H' or t1.avaluo_hasta is not null)
      left join av30_proceso.tasa t2
            on t2.eac = t1.eac
           and t2.cod_destino = d.codigo
           and t2.cod_comuna is null
           and t2.tasa > 0
           and t2.avaluo_desde = t1.avaluo_hasta
      left join av30_proceso.tasas ts
            on ts.eac = t1.eac
           and ts.cod_comuna = c.codigo
           and ts.cod_destino = d.codigo
     where ts.cod_comuna is null;

    -- tasas de comunas y destinos generales
    insert into av30_param_giro.tasas(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1)
    select p_id_proceso,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           t1.avaluo_desde,
           t1.tasa
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_param_giro.tasa t1
            on t1.id_proceso = p_id_proceso
           and t1.cod_destino is null
           and t1.cod_comuna is null
           and t1.tasa > 0
      left join av30_param_giro.tasas ts
            on ts.id_proceso = p_id_proceso
           and ts.cod_comuna = c.codigo
           and ts.cod_destino = d.codigo
     where ts.cod_comuna is null;

    call cierra_tarea(p_id_proceso, '0', 'registra_tasas_eac');
end;
//

delimiter ;
