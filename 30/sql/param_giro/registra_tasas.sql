delimiter ;

drop procedure if exists avaluo30.registra_tasas;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.registra_tasas(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_id_param_tasas int;

    if tarea_cerrada(p_id_proceso, '0', 'registra_tasas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'registra_tasas');

    -- tasas de comunas exentas (no expandimos, tasa_ref = 0)
    insert into av30_param_giro.tasas(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1)
    select p_id_proceso,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           t.avaluo_desde,
           t.tasa_ref
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_proceso.proceso s
            on s.id = p_id_proceso
      join av30_param_giro.param_tramo_tasa t
            on t.id_param_tasas = s.id_param_tasas
           and t.cod_comuna = c.codigo
           and t.cod_destino is null;

    -- tasas de destinos particulares
    insert into av30_param_giro.tasas(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo1,
           tasa1,
           avaluo2,
           tasa2)
    select p_id_proceso,
           c.codigo cod_comuna,
           d.codigo cod_destino,
           case when t1.param_avaluo_desde_reemplazo is null then t1.avaluo_desde
                when t1.param_avaluo_desde_reemplazo = 'monto_exencion' then s.monto_exencion
                when t1.param_avaluo_desde_reemplazo = 'monto_tasa_baja' then s.monto_tasa_baja
           end,
           case when t1.param_tasa_reemplazo is null then t1.tasa_ref
                when t1.param_tasa_reemplazo = 'tasa' then s.tasa
                when t1.param_tasa_reemplazo = 'tasa_baja' then s.tasa_baja
           end,
           case when t2.param_avaluo_desde_reemplazo is null then t2.avaluo_desde
                when t2.param_avaluo_desde_reemplazo = 'monto_exencion' then s.monto_exencion
                when t2.param_avaluo_desde_reemplazo = 'monto_tasa_baja' then s.monto_tasa_baja
           end,
           case when t2.param_tasa_reemplazo is null then t2.tasa_ref
                when t2.param_tasa_reemplazo = 'tasa' then s.tasa
                when t2.param_tasa_reemplazo = 'tasa_baja' then s.tasa_baja
           end
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_proceso.proceso s
            on s.id = p_id_proceso
      join av30_param_giro.param_tramo_tasa t1
            on t1.id_param_tasas = s.id_param_tasas
           and t1.cod_destino = d.codigo
           and t1.cod_comuna is null
           and t1.tasa_ref > 0
           and (coalesce(t1.cod_destino, '_') <> 'H' or t1.avaluo_hasta is not null)
      left join av30_param_giro.param_tramo_tasa t2
            on t2.id_param_tasas = l_id_param_tasas
           and t2.cod_destino = d.codigo
           and t2.cod_comuna is null
           and t2.tasa_ref > 0
           and t2.avaluo_desde = t1.avaluo_hasta
      left join av30_param_giro.tasas ts
            on ts.id_proceso = p_id_proceso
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
           case when t.param_avaluo_desde_reemplazo is null then t.avaluo_desde
                when t.param_avaluo_desde_reemplazo = 'monto_exencion' then s.monto_exencion
                when t.param_avaluo_desde_reemplazo = 'monto_tasa_baja' then s.monto_tasa_baja
           end,
           case when t.param_tasa_reemplazo is null then t.tasa_ref
                when t.param_tasa_reemplazo = 'tasa' then s.tasa
                when t.param_tasa_reemplazo = 'tasa_baja' then s.tasa_baja
           end
      from av30_general.comuna c
     cross join av30_general.destino d
      join av30_proceso.proceso s
            on s.id = p_id_proceso
      join av30_param_giro.param_tramo_tasa t
            on t.id_param_tasas = s.id_param_tasas
           and t.cod_destino is null
           and t.cod_comuna is null
           and t.tasa_ref > 0
      left join av30_param_giro.tasas ts
            on ts.id_proceso = p_id_proceso
           and ts.cod_comuna = c.codigo
           and ts.cod_destino = d.codigo
     where ts.cod_comuna is null;

    call cierra_tarea(p_id_proceso, '0', 'registra_tasas');
end;
//

delimiter ;
