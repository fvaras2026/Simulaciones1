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
