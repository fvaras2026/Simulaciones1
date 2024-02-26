use avaluo30;

delimiter ;
drop procedure if exists avaluo30.duplica_proceso;
drop procedure if exists avaluo30.duplica_proceso_y_parametros;
drop procedure if exists avaluo30.copia_parametros;
-- drop procedure if exists avaluo30.copia_param_const_calidad;
-- drop procedure if exists avaluo30.copia_param_const_calidad_linea;
-- drop procedure if exists avaluo30.copia_param_const_cambio_clase_calidad;
-- drop procedure if exists avaluo30.copia_param_const_clase;
-- drop procedure if exists avaluo30.copia_param_const_comuna_grupo_comunas;
-- drop procedure if exists avaluo30.copia_param_const_factor_comercial;
-- drop procedure if exists avaluo30.copia_param_const_grupo_comunas;
-- drop procedure if exists avaluo30.copia_param_giro_beneficio_adulto_mayor;
-- drop procedure if exists avaluo30.copia_param_giro_sin_sobretasa;
-- drop procedure if exists avaluo30.copia_param_giro_tasa;
-- drop procedure if exists avaluo30.copia_param_predio_dfl2;
-- drop procedure if exists avaluo30.copia_param_predio_sne;
-- drop procedure if exists avaluo30.copia_param_predio_ubicacion;
-- drop procedure if exists avaluo30.copia_param_proceso_eac_base;
-- drop procedure if exists avaluo30.copia_param_suelo_comuna_grupo_comunas;
-- drop procedure if exists avaluo30.copia_param_suelo_rebaja_camino;
-- drop procedure if exists avaluo30.copia_param_suelo_valor_suelo;
-- drop procedure if exists avaluo30.copia_param_terreno_area_homogenea;
-- drop procedure if exists avaluo30.copia_param_terreno_datos_linea;
-- drop procedure if exists avaluo30.copia_param_terreno_factor_altura;
-- drop procedure if exists avaluo30.copia_param_terreno_factor_frente_fondo;
-- drop procedure if exists avaluo30.copia_param_terreno_factor_superficie;
-- drop procedure if exists avaluo30.copia_param_terreno_frente;


delimiter //

create
-- definer = jnavarro 
procedure duplica_proceso_y_parametros(
    p_id_proceso int,
    p_simulacion int
)
modifies sql data
begin
    declare l_id_proceso_nuevo int;

    call duplica_proceso(p_id_proceso, p_simulacion);

    set l_id_proceso_nuevo = last_insert_id();

    call copia_parametros(p_id_proceso, l_id_proceso_nuevo);
end;
//

create 
-- definer = jnavarro 
procedure duplica_proceso(
    p_id_proceso int,
    p_simulacion int
)
modifies sql data
begin
    insert into av30_proceso.proceso(
           eac,
           simulacion,
           id_catastro,
           tipo,
           tipo_simulacion,
           es_simulacion0,
           es_final,
           descripcion,
           fecha_proceso,
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           piso_ref,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           moneda_terreno,
           moneda_construccion,
           moneda_simulacion,
           monto_uf,
           exencion_plenos_derechos,
           usa_datos_catastro,
           calcula_factor_frente_fondo,
           calcula_factor_rebaja_camino,
           calcula_montos_exencion,
           calcula_contribuciones,
           -- calcula_cuota_comparacion,
           ano_depreciacion
    )
    select 
           eac,
           p_simulacion,
           id_catastro,
           tipo,
           tipo_simulacion,
           es_simulacion0,
           es_final,
           descripcion,
           sysdate(), -- revisar esto!
           cuota_base_minima,
           factor_terreno,
           factor_construccion,
           piso_ref,
           tipo_moneda_terreno,
           tipo_moneda_construccion,
           moneda_terreno,
           moneda_construccion,
           moneda_simulacion,
           monto_uf,
           exencion_plenos_derechos,
           usa_datos_catastro,
           calcula_factor_frente_fondo,
           calcula_factor_rebaja_camino,
           calcula_montos_exencion,
           calcula_contribuciones,
           -- calcula_cuota_comparacion,
           ano_depreciacion
      from av30_proceso.proceso
     where id = p_id_proceso;
end;
//

create
-- definer = jnavarro 
procedure copia_parametros(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    -- call copia_param_const_calidad(               p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_const_calidad_linea(         p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_const_cambio_clase_calidad(  p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_const_clase(                 p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_const_comuna_grupo_comunas(  p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_const_factor_comercial(      p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_const_grupo_comunas(         p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_giro_beneficio_adulto_mayor( p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_giro_sin_sobretasa(          p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_giro_tasa(                   p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_predio_dfl2(                 p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_predio_sne(                  p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_predio_ubicacion(            p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_suelo_comuna_grupo_comunas(  p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_suelo_rebaja_camino(         p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_suelo_valor_suelo(           p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_terreno_area_homogenea(      p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_terreno_datos_linea(         p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_terreno_factor_altura(       p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_terreno_factor_frente_fondo( p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_terreno_factor_superficie(   p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_terreno_frente(              p_id_proceso_origen, p_id_proceso_destino);
    -- call copia_param_proceso_eac_base(            p_id_proceso_origen, p_id_proceso_destino);
end;
//

/*
create
-- definer = jnavarro 
procedure copia_param_const_calidad(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_construccion.calidad(
           id_proceso,
           cod_clase,
           calidad,
           valor_uf,
           valor_pesos,
           descripcion)
    select p_id_proceso_destino,
           cod_clase,
           calidad,
           valor_uf,
           valor_pesos,
           descripcion
      from av30_param_construccion.calidad
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_const_calidad_linea(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_construccion.calidad_linea(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad)
    select p_id_proceso_destino,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           calidad
      from av30_param_construccion.calidad_linea
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_const_cambio_clase_calidad(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_construccion.cambio_clase_calidad(
           eac_origen,
           cod_clase_origen,
           calidad_origen,
           id_proceso,
           cod_clase,
           calidad)
    select eac_origen,
           cod_clase_origen,
           calidad_origen,
           p_id_proceso_destino,
           cod_clase,
           calidad
      from av30_param_construccion.cambio_clase_calidad
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_const_clase(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_construccion.clase(
           id_proceso,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion)
    select p_id_proceso_destino,
           cod_clase,
           tipo,
           depreciacion,
           max_depreciacion,
           descripcion
      from av30_param_construccion.clase
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_const_comuna_grupo_comunas(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_construccion.comuna_grupo_comunas(
           id_proceso,
           cod_grupo_comunas,
           cod_comuna)
    select p_id_proceso_destino,
           cod_grupo_comunas,
           cod_comuna
      from av30_param_construccion.comuna_grupo_comunas
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_const_factor_comercial(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_construccion.factor_comercial(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector)
    select p_id_proceso_destino,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           factor_guia,
           factor_corrector
      from av30_param_construccion.factor_comercial
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_const_grupo_comunas(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_construccion.grupo_comunas(
           id_proceso,
           cod_grupo_comunas,
           factor)
    select p_id_proceso_destino,
           cod_grupo_comunas,
           factor
      from av30_param_construccion.grupo_comunas
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_giro_beneficio_adulto_mayor(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_giro.beneficio_adulto_mayor(
           id_proceso,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa)
    select p_id_proceso_destino,
           rol,
           contribucion_neta,
           contribucion_adicional,
           contribucion_sobretasa
      from av30_param_giro.beneficio_adulto_mayor
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_giro_sin_sobretasa(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_giro.sin_sobretasa(
           id_proceso,
           rol)
    select p_id_proceso_destino,
           rol
      from av30_param_giro.sin_sobretasa
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_giro_tasa(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_giro.tasa(
           id_proceso,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           tasa)
    select p_id_proceso_destino,
           cod_comuna,
           cod_destino,
           avaluo_desde,
           avaluo_hasta,
           tasa
      from av30_param_giro.tasa
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_predio_dfl2(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_predio.dfl2(
           id_proceso,
           rol,
           fraccion_dfl2)
    select p_id_proceso_destino,
           rol,
           fraccion_dfl2
      from av30_param_predio.dfl2
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_predio_sne(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_predio.sne(
           id_proceso,
           rol)
    select p_id_proceso_destino,
           rol
      from av30_param_predio.sne
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_predio_ubicacion(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_predio.ubicacion(
           id_proceso,
           rol,
           cod_ubicacion)
    select p_id_proceso_destino,
           p.rol,
           p.cod_ubicacion
      from av30_param_predio.ubicacion p
     where p.id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_proceso_eac_base(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_proceso.eac_base(
           id_proceso,
           eac_base,
           factor_avaluo_global,
           procesar)
    select p_id_proceso_destino,
           eac_base,
           factor_avaluo_global,
           procesar
      from av30_proceso.eac_base
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_suelo_comuna_grupo_comunas(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_suelo.comuna_grupo_comunas(
           id_proceso,
           cod_comuna,
           cod_grupo_comunas)
    select p_id_proceso_destino,
           cod_comuna,
           cod_grupo_comunas
      from av30_param_suelo.comuna_grupo_comunas
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_suelo_rebaja_camino(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_suelo.rebaja_camino(
           id_proceso,
           cod_grupo_comunas,
           tipo_camino,
           distancia_desde,
           distancia_hasta,
           porcentaje_deduccion)
    select p_id_proceso_destino,
           cod_grupo_comunas,
           tipo_camino,
           distancia_desde,
           distancia_hasta,
           porcentaje_deduccion
      from av30_param_suelo.rebaja_camino
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_suelo_valor_suelo(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_suelo.valor_suelo(
           id_proceso,
           cod_comuna,
           sector,
           clase,
           valor)
    select p_id_proceso_destino,
           cod_comuna,
           sector,
           clase,
           valor
      from av30_param_suelo.valor_suelo
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_terreno_area_homogenea(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_terreno.area_homogenea(
           id_proceso,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf,
           valor_pesos)
    select p_id_proceso_destino,
           cod_comuna,
           cod_ah,
           nombre_ah,
           factor,
           superficie_maxima,
           valor_uf,
           valor_pesos
      from av30_param_terreno.area_homogenea
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_terreno_datos_linea(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_terreno.datos_linea(
           id_proceso,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select p_id_proceso_destino,
           cod_comuna,
           manzana,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno
      from av30_param_terreno.datos_linea
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_terreno_factor_altura(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_terreno.factor_altura(
           id_proceso,
           cod_comuna,
           cod_ah,
           -- cod_ubicacion,
           piso_desde,
           piso_hasta,
           factor)
    select p_id_proceso_destino,
           cod_comuna,
           cod_ah,
           -- cod_ubicacion,
           piso_desde,
           piso_hasta,
           factor
      from av30_param_terreno.factor_altura
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_terreno_factor_frente_fondo(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_terreno.factor_frente_fondo(
           id_proceso,
           cuociente_desde,
           cuociente_hasta,
           factor)
    select p_id_proceso_destino,
           cuociente_desde,
           cuociente_hasta,
           factor
      from av30_param_terreno.factor_frente_fondo
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_terreno_factor_superficie(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_terreno.factor_superficie(
           id_proceso,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor)
    select p_id_proceso_destino,
           cod_comuna,
           cod_ah,
           superficie_desde,
           superficie_hasta,
           factor
      from av30_param_terreno.factor_superficie
     where id_proceso = p_id_proceso_origen;
end;
//

create
-- definer = jnavarro 
procedure copia_param_terreno_frente(
    p_id_proceso_origen int,
    p_id_proceso_destino int
)
modifies sql data
begin
    insert into av30_param_terreno.frente(
           id_proceso,
           rol,
           num_linea,
           frente)
    select p_id_proceso_destino,
           p.rol,
           p.num_linea,
           p.frente
      from av30_param_terreno.frente p
     where p.id_proceso = p_id_proceso_origen;
end;
//
*/

delimiter ;
