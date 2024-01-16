use avaluo30;

-- reav_setup: realiza setup para diferentes procesamientos

delimiter ;
drop procedure if exists avaluo30.reav_setup13;
drop procedure if exists avaluo30.reav_setup15;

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

create 
-- definer = jnavarro
procedure reav_setup_param(
    p_id_proceso_param int
) modifies sql data
begin
-- TODO: hacer andar esto, generalizar!
update av30_proceso.proceso p
   set eac = '16',
       factor_terreno = 0.6,
       factor_construccion = 0.5,
       beneficio_casa_patronal = 10633717,
       moneda_terreno = 20232
 where id = -1;
update eac_operacion set eac = '16';
update av30_param_giro.tasa 
   set cod_comuna = 'SNE',
       cod_destino = 'SNE'
 where id_proceso = -1
   and cod_comuna is null 
   and cod_destino is null;
update av30_param_giro.tasa 
   set cod_comuna = null,
       cod_destino = null
 where id_proceso = -1
   and cod_comuna = 'AGR' 
   and cod_destino = 'AGR';
-- av30_param_construccion.grupo_comunas!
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
