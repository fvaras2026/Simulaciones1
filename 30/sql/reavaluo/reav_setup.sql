use avaluo30;

-- reav_setup: realiza setup para diferentes procesamientos

delimiter ;
drop procedure if exists avaluo30.reav_setup13;
drop procedure if exists avaluo30.reav_setup15;
drop procedure if exists avaluo30.reav_setup_param_proceso;

delimiter //

create 
-- definer = jnavarro
procedure reav_setup13(
) modifies sql data
begin
    call set_eac_operacion('13');

    update av30_proceso.proceso
       set eac = '13',
           factor_construccion = 1,
           factor_terreno = 1,
           piso_ref = 5,
           exencion_plenos_derechos = 210127,
           tipo_moneda_construccion = '$',
           tipo_moneda_terreno = '$',
           moneda_construccion = 20192,
           moneda_terreno = 20192,
           moneda_simulacion = 20201,
           monto_uf = 27953.42,
           usa_datos_catastro = 0,
           calcula_factor_frente_fondo = 0,
           calcula_factor_rebaja_camino = 1,
           calcula_contribuciones = 0,
           -- calcula_cuota_comparacion = 0,
           ano_depreciacion = null
     where id = -1;

    update av30_param_construccion.clase
       set depreciacion = 1.5
     where id_proceso = -1
       and cod_clase = 'G';

    delete from av30_param_construccion.calidad
     where id_proceso = -1;

    insert into av30_param_construccion.calidad(
           id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           valor_pesos,
           descripcion
    )
    select -1, -- id_proceso
           c.cod_clase,
           c.calidad,
           c.valor_uf,
           c.valor_pesos,
           c.descripcion
      from av30_proceso.proceso p
      join av30_param_construccion.calidad c
            on c.id_proceso = p.id
     where p.eac = '13'
       and p.tipo = 'parametros';

    delete from av30_param_construccion.grupo_comunas
     where id_proceso = -1;
end;
//

create 
-- definer = jnavarro
procedure reav_setup15(
) modifies sql data
begin
    call set_eac_operacion('15');

    update av30_proceso.proceso
       set eac = '15',
           factor_construccion = 1,
           factor_terreno = 1,
           piso_ref = 5,
           exencion_plenos_derechos = 210127,
           tipo_moneda_construccion = 'UF',
           tipo_moneda_terreno = '$',
           moneda_construccion = 20212,
           moneda_terreno = 20212,
           moneda_simulacion = 20231,
           monto_uf = 29766.28,
           usa_datos_catastro = 0,
           calcula_factor_frente_fondo = 0,
           calcula_factor_rebaja_camino = 0,
           calcula_contribuciones = 1,
           -- calcula_cuota_comparacion = 1,
           ano_depreciacion = null
     where id = -1;

    update av30_param_construccion.clase
       set depreciacion = 1.0
     where id_proceso = -1
       and cod_clase = 'G';

    -- pendiente calidad!
    
    delete from av30_param_construccion.grupo_comunas
     where id_proceso = -1;

    insert into av30_param_construccion.grupo_comunas(cod_grupo_comunas, factor) values('02', 0.9);
    insert into av30_param_construccion.grupo_comunas(cod_grupo_comunas, factor) values('03', 0.8);
    insert into av30_param_construccion.grupo_comunas(cod_grupo_comunas, factor) values('04', 0.7);
end;
//

create 
-- definer = jnavarro
procedure reav_setup_param_proceso(
    p_id_proceso_param int
) modifies sql data
begin
    -- parametros proceso
    update av30_proceso.proceso p
      join av30_proceso.proceso s on s.id = p_id_proceso_param
       set p.eac = s.eac,
           p.es_simulacion0 = s.es_simulacion0,
           p.usa_datos_catastro = s.usa_datos_catastro,
           p.calcula_factor_frente_fondo = s.calcula_factor_frente_fondo,
           p.calcula_factor_rebaja_camino = s.calcula_factor_rebaja_camino,
           p.calcula_montos_exencion = s.calcula_montos_exencion,
           p.calcula_contribuciones = s.calcula_contribuciones,
           p.cuota_base_minima = s.cuota_base_minima,
           p.piso_ref = s.piso_ref,
           p.ano_depreciacion = s.ano_depreciacion,
           p.factor_terreno = s.factor_terreno,
           p.factor_construccion = s.factor_construccion,
           p.exencion_plenos_derechos = s.exencion_plenos_derechos,
           p.beneficio_casa_patronal = s.beneficio_casa_patronal,
           p.tipo_moneda_terreno = s.tipo_moneda_terreno,
           p.tipo_moneda_construccion = s.tipo_moneda_construccion,
           p.moneda_terreno = s.moneda_terreno,
           p.moneda_construccion = s.moneda_construccion,
           p.moneda_simulacion = s.moneda_simulacion,
           p.monto_uf = s.monto_uf
     where p.id = -1;

    -- eac operacion
    update eac_operacion e
      join av30_proceso.proceso s on s.id = p_id_proceso_param
       set e.eac = s.eac;

    -- tasa
    delete 
      from av30_param_giro.tasa
     where id_proceso = -1;
    insert into av30_param_giro.tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           tasa 
    )
    select -1,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           tasa 
      from av30_param_giro.tasa
     where id_proceso = p_id_proceso_param;

    -- correccion de monto exencion, TODO: generalizar!
    update av30_param_giro.tasa
       set avaluo_hasta = 24222145
     where id_proceso = -1
       and cod_comuna is null 
       and cod_destino is null 
       and avaluo_desde = 0
       and avaluo_hasta > 0;
    update av30_param_giro.tasa
       set avaluo_desde = 24222145
     where id_proceso = -1
       and cod_comuna is null 
       and cod_destino is null 
       and avaluo_desde > 0
       and avaluo_hasta is null;

    -- factor comuna
    delete
      from av30_param_construccion.grupo_comunas
     where id_proceso = -1;
    insert into av30_param_construccion.grupo_comunas(
           id_proceso,
           cod_grupo_comunas,
           factor
    )
    select -1,
           cod_grupo_comunas,
           factor
      from av30_param_construccion.grupo_comunas
     where id_proceso = p_id_proceso_param;
end;
//

/*
-- verificaciones:

select c2.cod_clase,
       c2.depreciacion,
       c3.depreciacion,
       c2.max_depreciacion,
       c3.max_depreciacion
  -- from avaluo20.clase c2
  from av30_param_construccion.clase c2
  join av30_param_construccion.clase c3
        on c3.id_proceso = -1
       and c3.cod_clase = c2.cod_clase
 -- where c2.id_proceso = 533
 where c2.id_proceso = 179
   and c2.depreciacion <> c3.depreciacion;

select t.id_proceso,
       t.cod_clase,
       t.calidad,
       d.valor_pesos,
       t.valor_uf,
       d.valor_pesos,
       t.valor_pesos
  from av30_param_construccion.calidad t
  join av30_param_construccion.calidad d
        on d.id_proceso = -1
       and d.cod_clase = t.cod_clase
       and d.calidad = t.calidad
       and d.valor_pesos <> t.valor_pesos
 where t.id_proceso = 179;
*/

delimiter ;
