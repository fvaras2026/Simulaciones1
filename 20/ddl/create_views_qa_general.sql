use qa;

/* drop views */

drop view if exists v_simulacion cascade;
drop view if exists v_tablas cascade;
drop view if exists v_test_contribuciones cascade;
drop view if exists v_test_lineas cascade;
drop view if exists v_test_predios cascade;

/* create views */

create view v_simulacion as
select id,
       eac,
       origen,
       simulacion,
       tipo,
       es_final,
       descripcion,
       simulacion_catastro,
       id_simulacion_avaluo
  from avaluo20.simulacion
 order by id;

create view v_tablas as
select 
     table_schema as base, 
     table_name as tabla, 
     round(((data_length + index_length) / 1024 / 1024), 2) `tamano (MB)` 
from information_schema.tables 
order by (data_length + index_length) desc;

create view v_test_lineas as
select p.nombre as prueba, 
       s.id id_simulacion,
       s.origen,
       l.rol,
       l.tipo,
       l.num_linea,
       l.cod_ah,
       l.cod_destino_predio,
       l.cod_destino,
       l.ano_construccion,
       l.superficie,
       l.frente,
       l.fondo,
       l.cod_clase,
       l.calidad,
       l.numero_piso,
       l.factor_altura,
       l.factor_comuna_ah,
       l.factor_comunal,
       l.factor_condicion,
       l.factor_corrector_comercial,
       l.factor_corrector_terreno,
       l.factor_depreciacion,
       l.factor_excepcion,
       l.cuoc_frente_fondo,
       l.factor_frente_fondo,
       l.factor_guia_comercial,
       l.factor_guia_terreno,
       l.factor_otros,
       l.factor_superficie,
       l.valor_unitario,
       l.avaluo
  from avaluo20.prueba p
  join avaluo20.simulacion s
        on s.id = p.id_simulacion
  join avaluo20.linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol
 union
select p.nombre as prueba, 
       s.id id_simulacion,
       s.origen,
       l.rol,
       l.tipo,
       l.num_linea,
       l.cod_ah,
       l.cod_destino_predio,
       l.cod_destino,
       l.ano_construccion,
       l.superficie,
       l.frente,
       l.fondo,
       l.cod_clase,
       l.calidad,
       l.numero_piso,
       l.factor_altura,
       l.factor_comuna_ah,
       l.factor_comunal,
       l.factor_condicion,
       l.factor_corrector_comercial,
       l.factor_corrector_terreno,
       l.factor_depreciacion,
       l.factor_excepcion,
       l.cuoc_frente_fondo,
       l.factor_frente_fondo,
       l.factor_guia_comercial,
       l.factor_guia_terreno,
       l.factor_otros,
       l.factor_superficie,
       l.valor_unitario,
       l.avaluo
  from avaluo20.prueba p
  join avaluo20.simulacion s
        on s.origen = 'test'
  join avaluo20.linea l
        on l.id_simulacion = s.id
       and l.rol = p.rol
 order by prueba, rol, tipo, num_linea, id_simulacion;

create view v_test_predios as
select pr.nombre as prueba, 
       s.id as id_simulacion,
       s.origen,
       p.rol,
       p.tipo,
       p.cod_ah,
       p.tiene_bien_comun,
       p.rol_padre,
       p.cod_destino,
       p.cod_ubicacion,
       p.superficie,
       p.superficie_partes,
       p.superficie_agregada,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       p.cod_exencion,
       p.factor_exencion,
       p.avaluo_terreno,
	   p.avaluo_construccion,
	   p.avaluo_global,
       p.factor_avaluo_global,
	   p.avaluo_partes,
       p.avaluo_bienes_comunes,
       p.avaluo_total,
       p.avaluo_exento_comuna,
       p.avaluo_exento_factor,
       p.avaluo_exento_partes,
       p.avaluo_exento_habitacional,
       p.avaluo_exento_total,
       p.avaluo_exento
  from avaluo20.prueba pr
  join avaluo20.simulacion s
        on s.id = pr.id_simulacion
  join avaluo20.predio p
        on p.id_simulacion = pr.id_simulacion
       and p.rol = pr.rol
 union
select pr.nombre as prueba, 
       s.id as id_simulacion,
       s.origen,
       p.rol,
       p.tipo,
       p.cod_ah,
       p.tiene_bien_comun,
       p.rol_padre,
       p.cod_destino,
       p.cod_ubicacion,
       p.superficie,
       p.superficie_partes,
       p.superficie_agregada,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       p.cod_exencion,
       p.factor_exencion,
       p.avaluo_terreno,
	   p.avaluo_construccion,
	   p.avaluo_global,
       p.factor_avaluo_global,
	   p.avaluo_partes,
       p.avaluo_bienes_comunes,
       p.avaluo_total,
       p.avaluo_exento_comuna,
       p.avaluo_exento_factor,
       p.avaluo_exento_partes,
       p.avaluo_exento_habitacional,
       p.avaluo_exento_total,
       p.avaluo_exento
  from avaluo20.prueba pr
  join avaluo20.simulacion s
        on s.origen = 'test'
  join avaluo20.predio p
        on p.id_simulacion = s.id
       and p.rol = pr.rol
 order by prueba, rol, id_simulacion;

create view v_test_contribuciones as
select pr.nombre as prueba, 
       s.id as id_simulacion,
       s.origen,
       c.rol,
       p.tipo,
       c.cuota_comparacion,
       c.cuota_base,
       c.cuota_sin_benef_alza_gradual,
       c.cuota_adicional,
       c.cuota_sobretasa,
       c.cuota_neta_bam,
       c.cuota_adicional_bam,
       c.cuota_sobretasa_bam,
       c.cuota_neta1,
       c.cuota1_concepto,
       c.cuota1,
       c.cuota_neta2,
       c.cuota2_concepto,
       c.cuota2
  from avaluo20.prueba pr
  join avaluo20.simulacion s
        on s.id = pr.id_simulacion
  join avaluo20.predio p
        on p.id_simulacion = pr.id_simulacion
       and p.rol = pr.rol
  join avaluo20.contribucion c
        on c.id_simulacion = pr.id_simulacion
       and c.rol = pr.rol
 union
select pr.nombre as prueba, 
       s.id as id_simulacion,
       s.origen,
       c.rol,
       p.tipo,
       c.cuota_comparacion,
       c.cuota_base,
       c.cuota_sin_benef_alza_gradual,
       c.cuota_adicional,
       c.cuota_sobretasa,
       c.cuota_neta_bam,
       c.cuota_adicional_bam,
       c.cuota_sobretasa_bam,
       c.cuota_neta1,
       c.cuota1_concepto,
       c.cuota1,
       c.cuota_neta2,
       c.cuota2_concepto,
       c.cuota2
  from avaluo20.prueba pr
  join avaluo20.simulacion s
        on s.origen = 'test'
  join avaluo20.predio p
        on p.id_simulacion = s.id
       and p.rol = pr.rol
  join avaluo20.contribucion c
        on c.id_simulacion = s.id
       and c.rol = pr.rol
 order by prueba, rol, id_simulacion;
