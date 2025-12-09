create table avaluo30.result_alges as
select p.rol,
       p.tipo,
       p.tiene_bien_comun,
       p.piso_maximo,
       pm.piso_maximo piso_maximo_corregido,
       ubc.num_unidades unidades_en_bc,
       a.num_linea,
       l.superficie,
       l.ano_construccion,
       l.cod_clase,
       l.calidad,
       pa.vc_simple vc_alges,
       vu.valor_unitario vc_ms,
       a.valor_unitario
  from av30_proceso.proceso s 
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_stage.predios_alges pa 
        on pa.rol = p.rol
  left join av30_catastro_ext.unidades_bc ubc
        on ubc.id_catastro = s.id_catastro 
       and ubc.rol = p.rol
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s.id_catastro
       and pm.rol = p.rol 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id 
       and vu.rol = p.rol
       and vu.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id 
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.eac = '19'
   and s.simulacion = 45;

alter table avaluo30.result_alges
  add primary key (rol, num_linea);

alter table avaluo30.result_alges
  add situacion varchar(500);

select situacion,
       count(*)
  from avaluo30.result_alges
 group by 1
 order by 2 desc;

update avaluo30.result_alges
   set situacion = 'iguales'
 where abs(vc_alges - vc_ms) < 0.00001;

update avaluo30.result_alges r
   set r.situacion = 'iguales, con mas de una linea de construccion'
 where r.situacion = 'iguales'
   and exists (select 1
                 from av30_catastro.linea l
				where l.id_catastro = 13
                  and l.rol = r.rol
                  and l.tipo_construccion = 1
                  and l.num_linea <> r.num_linea); 

update avaluo30.result_alges r
  join avaluo30.result_alges l
        on l.rol = r.rol
       and l.situacion = 'iguales'
   set r.situacion = 'varias lineas, otra linea representante'
 where r.situacion is null;

update avaluo30.result_alges r
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 45
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_stage.predios_alges pa 
        on pa.rol = r.rol
   set r.situacion = 'dif en probabilidades'    
 where r.situacion is null
   and abs(vu.prb_clase1 - pa.p1) > 0.000001;

update avaluo30.result_alges r
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 45
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_stage.predios_alges pa 
        on pa.rol = r.rol
  join av30_simulacion.linea_construccion_ml l
        on l.id_proceso = s.id
       and l.rol = r.rol
       and l.num_linea = r.num_linea
   set r.situacion = 'dif en probabilidades: dif en calidad'
 where r.situacion = 'dif en probabilidades'
   and l.calidad <> pa.calidad;

update avaluo30.result_alges r
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 45
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_stage.predios_alges pa 
        on pa.rol = r.rol
  join av30_simulacion.linea_construccion_ml l
        on l.id_proceso = s.id
       and l.rol = r.rol
       and l.num_linea = r.num_linea
   set r.situacion = 'dif en material acero'
 where r.situacion is null
   and l.mtrl_acero <> pa.mtrl_acero;

select r.rol,
       r.num_linea,
       vu.prb_clase1,
       pa.p1,
       abs(vu.prb_clase1 - pa.p1) dif,
       l.calidad,
       pa.calidad,
       l.calidad_dummy,
       pa.calidad_dummy,
       l.dest_bodega_habitacional,
       pa.dest_bodega_hab,
       l.dest_comercio,
       pa.dest_comercio,
       l.dest_equipamiento,
       pa.dest_equipamiento,
       l.dest_estacionamiento,
       pa.dest_estacionamiento,
       l.dest_habitacional,
       pa.dest_habitacional,
       l.dest_oficina,
       pa.dest_oficina,
       l.dest_otros,
       pa.dest_otros,
       l.dest_productivo,
       pa.dest_productivo,
       l.zona_austral,
       pa.zona_austral,
       l.zona_centro,
       pa.zona_centro,
       l.zona_norte,
       pa.zona_norte,
       l.zona_sur,
       pa.zona_sur,
       l.cons_0_1979,
       pa.cons_0_1979,
       l.cons_1980_1999,
       pa.cons_1980_1999,
       l.cons_2000_2009,
       pa.cons_2000_2009,
       l.cons_2010_,
       pa.cons_2010_,
       l.num_pisos,
       pa.num_pisos,
       l.unidades_en_bc,
       pa.unidades_en_bc
  from av30_proceso.proceso s
  join avaluo30.result_alges r
        on r.situacion is null
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_stage.predios_alges pa 
        on pa.rol = r.rol
  join av30_simulacion.linea_construccion_ml l
        on l.id_proceso = s.id
       and l.rol = r.rol
       and l.num_linea = r.num_linea
 where s.eac = '19'
   and s.simulacion = 45
 order by 1, 2;
