delimiter ;
drop procedure if exists procesa_cambio_tasas;
drop procedure if exists main_cambio_tasas;

delimiter //
create 
-- definer = jnavarro
procedure procesa_cambio_tasas(
    p_id_simulacion_avaluo int,
    p_exencion_habitacional decimal(20,0),
    p_cambio_tasa decimal(20,0),
    inout p_simulacion int,
    out p_id_simulacion int
) modifies sql data
begin
    if p_simulacion is null then
        select coalesce(max(s.simulacion), 0) + 1
          into p_simulacion
          from simulacion s
          join simulacion base
                on base.id = p_id_simulacion_avaluo
               and base.eac = s.eac;
    end if;

    insert into simulacion(
           id_simulacion_avaluo,
           eac,
           origen,
           simulacion,
           tipo,
           es_final,
           descripcion,
           fecha_creacion,
           fecha_proceso,
           max_incremento_cuota_1,
           max_incremento_cuota_anual,
           factor_contribucion_adicional,
           tasa_menor,
           tasa_mayor,
           cuota_base_minima,
           ipc_desde_creacion,
           factor_pc,
           factor_linea_terreno,
           factor_linea_construccion,
           piso_ref,
           uf,
           avaluo_exento_hab_anterior,
           avaluo_cambio_tasa_anterior,
           avaluo_exento_hab_indicado,
           avaluo_cambio_tasa_indicado
           )
    select s.id,
           s.eac,
           'A', -- origen
           p_simulacion,
           'T',
           0,
           'simulacion cambio de tasas',
           now(),
           sysdate(), -- revisar esto!
           s.max_incremento_cuota_1,
           s.max_incremento_cuota_anual,
           s.factor_contribucion_adicional,
           -1, -- s.tasa_menor,
           -1, -- s.tasa_mayor,
           s.cuota_base_minima,
           s.ipc_desde_creacion,
           s.factor_pc,
           s.factor_linea_terreno,
           s.factor_linea_construccion,
           s.piso_ref,
           s.uf,
           s.avaluo_exento_hab_anterior,
           s.avaluo_cambio_tasa_anterior,
           p_exencion_habitacional,
           p_cambio_tasa
      from simulacion s
     where s.id = p_id_simulacion_avaluo;

    -- se obtiene id simulacion insertada
    set p_id_simulacion = last_insert_id();

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'procesa_cambio_tasas.insert simulacion finalizado');
    commit;

    insert into tasa_contribucion(
           id_simulacion,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           hasta_avaluo,
           tasa)
    select p_id_simulacion,
           cod_comuna,
           cod_destino,
           desde_avaluo,
           coalesce(hasta_avaluo, 99999999999999999999),
           tasa
      from tasa_contribucion
     where id_simulacion = -1; 

    update tasa_contribucion t
      left join tasa_contribucion a
            on a.id_simulacion = t.id_simulacion
           and coalesce(a.cod_comuna, '-') = coalesce(t.cod_comuna, '-')
           and coalesce(a.cod_destino, '-') = coalesce(t.cod_destino, '-')
           and a.hasta_avaluo < t.hasta_avaluo
      left join tasa_contribucion x
            on x.id_simulacion = t.id_simulacion
           and coalesce(x.cod_comuna, '-') = coalesce(t.cod_comuna, '-')
           and coalesce(x.cod_destino, '-') = coalesce(t.cod_destino, '-')
           and x.hasta_avaluo < t.hasta_avaluo
           and x.hasta_avaluo > a.hasta_avaluo
       set t.desde_avaluo = coalesce(a.hasta_avaluo, 0)
     where t.id_simulacion = p_id_simulacion
       and x.id_simulacion is null;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'procesa_cambio_tasas.insert tasa_contribucion finalizado');
    commit;

    -- se copia sim_predio
    insert into sim_predio(
           id_simulacion,
           rol,
           eac_base,
           tipo,
           tiene_bien_comun,
           cod_comuna,
           manzana,
           num_predio,
           rol_actual,
           cod_comuna_actual,
           manzana_actual,
           num_predio_actual,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_partes,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           factor_exencion2,
           cod_exencion_particular,
           factor_exencion_particular,
           otro,
           tasa_menor_anterior,
           tasa_mayor_anterior,
           tasa_menor,
           tasa_mayor,
           cod_ah,
           factor_altura,
           cod_excepcion,
           factor_excepcion,
           rol_bc,
           factor_prorrateo_bc,
           avaluo_bc,
           avaluo_bc_prorrateado,
           avaluo_terreno_anterior,
           avaluo_construccion_anterior,
           avaluo_total_anterior,
           avaluo_exento_anterior,
           avaluo_exento_anterior_externo,
           avaluo_exento_comuna_anterior,
           avaluo_exento_partes_anterior,
           avaluo_exento_habita_anterior,
           avaluo_lineas_terreno,
           avaluo_lineas_construccion,
           avaluo_global,
           factor_avaluo_global,
           avaluo_partes,
           avaluo_bienes_comunes,
           avaluo_total_externo,
           avaluo_exento_comuna,
           avaluo_exento_partes,
           avaluo_exento_habitacional,
           avaluo_exento_total,
           avaluo_total_anterior_brmaecontot,
           avaluo_exento_anterior_brmaecontot,
           avaluo_total_brmaecontot,
           avaluo_exento_brmaecontot,
           hay_reavaluo,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_sobretasa,
           hay_sobretasa,
           cuota_comparacion,
           cuota_base,
           cuota_sin_benef_alza_gradual)
    select p_id_simulacion,
           p.rol,
           p.eac_base,
           p.tipo,
           p.tiene_bien_comun,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_actual,
           p.cod_comuna_actual,
           p.manzana_actual,
           p.num_predio_actual,
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.superficie_partes,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.cod_exencion1,
           p.ano_exencion1,
           p.factor_exencion1,
           p.cod_exencion2,
           p.ano_exencion2,
           p.factor_exencion2,
           p.cod_exencion_particular,
           p.factor_exencion_particular,
           p.otro,
           p.tasa_menor_anterior,
           p.tasa_mayor_anterior,
           p.tasa_menor,
           p.tasa_mayor,
           p.cod_ah,
           p.factor_altura,
           p.cod_excepcion,
           p.factor_excepcion,
           p.rol_bc,
           p.factor_prorrateo_bc,
           p.avaluo_bc,
           p.avaluo_bc_prorrateado,
           p.avaluo_terreno_anterior,
           p.avaluo_construccion_anterior,
           p.avaluo_total_anterior,
           p.avaluo_exento_anterior,
           p.avaluo_exento_anterior_externo,
           p.avaluo_exento_comuna_anterior,
           p.avaluo_exento_partes_anterior,
           p.avaluo_exento_habita_anterior,
           p.avaluo_lineas_terreno,
           p.avaluo_lineas_construccion,
           p.avaluo_global,
           p.factor_avaluo_global,
           p.avaluo_partes,
           p.avaluo_bienes_comunes,
           p.avaluo_total_externo,
           p.avaluo_exento_comuna,
           p.avaluo_exento_partes,
           p.avaluo_exento_habitacional,
           p.avaluo_exento_total,
           p.avaluo_total_anterior_brmaecontot,
           p.avaluo_exento_anterior_brmaecontot,
           p.avaluo_total_brmaecontot,
           p.avaluo_exento_brmaecontot,
           p.hay_reavaluo,
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_sobretasa,
           p.hay_sobretasa,
           p.cuota_comparacion,
           p.cuota_base,
           p.cuota_sin_benef_alza_gradual
      from sim_predio p
     where p.id_simulacion = p_id_simulacion_avaluo;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'procesa_cambio_tasas.insert sim_predio finalizado');
    commit;

    call calcula_avaluo_exento(p_id_simulacion);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'procesa_cambio_tasas.calcula avaluo exento finalizado');
    commit;

    call calcula_contribuciones_rango_avaluo(p_id_simulacion);

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'procesa_cambio_tasas.calcula contribuciones finalizado');
    commit;

    -- call completa_info_predios(p_id_simulacion);
    commit;
end;
//

create 
-- definer = jnavarro
procedure main_cambio_tasas(
    p_id_simulacion_avaluo int,
    p_exencion_habitacional decimal(20,0),
    p_cambio_tasa decimal(20,0)
) modifies sql data
begin
    declare l_simulacion int;
    declare l_id_simulacion int;
    
    call procesa_cambio_tasas(
        p_id_simulacion_avaluo, 
        p_exencion_habitacional, 
        p_cambio_tasa,
        l_simulacion, 
        l_id_simulacion);
end;
//

delimiter ;

/*

nuevos valores:

insert into tasa_contribucion(cod_destino, hasta_avaluo, tasa) values('H', 20000000, 0);
insert into tasa_contribucion(cod_destino, hasta_avaluo, tasa) values('H', 30000000, 0.1);
insert into tasa_contribucion(cod_destino, tasa) values('H', 1.1);

update tasa_contribucion
   set tasa = 0.2
 where id_simulacion = -1
   and cod_comuna is null
   and cod_destino = 'H'
   and hasta_avaluo = 47360490;

update tasa_contribucion
   set hasta_avaluo = 300000000
 where id_simulacion = -1
   and cod_comuna is null
   and cod_destino = 'H'
   and hasta_avaluo is null;

update simulacion
   set avaluo_exento_hab_indicado = 20000000
 where id = -1;


restitucion valores originales:

delete 
  from tasa_contribucion
 where id_simulacion = -1
   and cod_destino = 'H'
   and hasta_avaluo = 20000000;

update tasa_contribucion
   set tasa = 0
 where id_simulacion = -1
   and cod_destino = 'H'
   and tasa = 0.3;
   
prueba:
    call main_cambio_tasas(101, 20000000, 169144585);
*/
