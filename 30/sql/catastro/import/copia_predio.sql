delimiter ;
drop procedure if exists avaluo30.copia_predio;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.copia_predio(
    p_rol_cnp varchar(15),
    p_id_catastro_origen int,
    p_id_catastro_destino int
)
modifies sql data
begin
    insert into av30_catastro.predio(
           id_catastro,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           rol_padre,
           eac_base,
           tipo,
           tipo_sne,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           superficie_construccion,
           superficie_partes,
           volumen_construccion,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           piso_maximo,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_redondeo,
           avaluo,
           avaluo_exento_dw,
           moneda_avaluo_exento_dw,
           avaluo_exento,
           anulacion_sobretasa,
           tipo_abandono,
           inicio_sobretasa,
           fin_periodo)
    select p_id_catastro_destino,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.eac_base,
           p.tipo,
           p.tipo_sne,
           p.tipo_camino,
           p.distancia_a_camino,
           p.tiene_bien_comun,
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.superficie_terreno,
           p.superficie_construccion,
           p.superficie_partes,
           p.volumen_construccion,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.piso_maximo,
           p.otro,
           p.avaluo_terreno,
           p.avaluo_construccion,
           p.avaluo_global,
           p.avaluo_agroindustrial,
           p.avaluo_casa_patronal,
           p.avaluo_obras_complementarias,
           p.avaluo_redondeo,
           p.avaluo,
           p.avaluo_exento_dw,
           p.moneda_avaluo_exento_dw,
           p.avaluo_exento,
           p.anulacion_sobretasa,
           p.tipo_abandono,
           p.inicio_sobretasa,
           p.fin_periodo
      from av30_catastro.predio p
      left join av30_catastro.predio d
            on d.id_catastro = p_id_catastro_destino
           and d.rol = p.rol
     where p.id_catastro = p_id_catastro_origen
       and p.rol = p_rol_cnp
       and d.rol is null;

    insert into av30_catastro.linea(
           id_catastro,
           rol,
           tipo,
           num_linea,
           cod_destino_predio,
           cod_destino,
           superficie,
           cod_exencion,
           ano_construccion,
           cod_clase,
           calidad,
           numero_piso,
           cod_condicion,
           sector,
           cod_ah,
           frente,
           fondo_ext,
           cod_excepcion,
           factor_altura,
           factor_ah,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_superficie,
           factor_rebaja_camino,
           factor_comuna,
           factor_condicion,
           factor_corrector_comercial,
           factor_depreciacion,
           factor_guia_comercial,
           factor_otros,
           avaluo
    )
    select p_id_catastro_destino,
           l.rol,
           l.tipo,
           l.num_linea,
           l.cod_destino_predio,
           l.cod_destino,
           l.superficie,
           l.cod_exencion,
           l.ano_construccion,
           l.cod_clase,
           l.calidad,
           l.numero_piso,
           l.cod_condicion,
           l.sector,
           l.cod_ah,
           l.frente,
           l.fondo_ext,
           l.cod_excepcion,
           l.factor_altura,
           l.factor_ah,
           l.factor_corrector_terreno,
           l.factor_excepcion,
           l.factor_frente_fondo,
           l.factor_guia_terreno,
           l.factor_superficie,
           l.factor_rebaja_camino,
           l.factor_comuna,
           l.factor_condicion,
           l.factor_corrector_comercial,
           l.factor_depreciacion,
           l.factor_guia_comercial,
           l.factor_otros,
           l.avaluo
      from av30_catastro.linea l
      left join av30_catastro.linea d
            on d.id_catastro = p_id_catastro_destino
           and d.rol = l.rol
           and d.tipo = l.tipo
           and d.num_linea = l.num_linea
     where l.id_catastro = p_id_catastro_origen
       and l.rol = p_rol_cnp
       and d.rol is null;
end;
//

delimiter ;
