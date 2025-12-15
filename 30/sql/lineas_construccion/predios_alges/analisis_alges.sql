create table av30_alges.predios_50000 (
    rol varchar(15) not null,
    num_pisos int,
    unidades_en_bc int,
    vuc_alges decimal(20, 12),
    zona_norte int,
    zona_centro int,
    zona_sur int,
    zona_austral int,
    altura int,
    calidad_dummy int,
    calidad int,
    mtrl_acero int,
    mtrl_adobe int,
    mtrl_albanileria int,
    mtrl_hormigon int,
    mtrl_madera int,
    mtrl_prefabricado int,
    cons_0_1979 int,
    cons_1980_1999 int,
    cons_2000_2009 int,
    cons_2010_ int,
    dest_bodega_hab int,
    dest_comercio int,
    dest_equipamiento int,
    dest_estacionamiento int,
    dest_habitacional int,
    dest_oficina int,
    dest_otros int,
    dest_productivo int,
    vc_alges decimal(20, 12),
    vc_simple decimal(20, 12),
    p1 decimal(20, 15),
    p2 decimal(20, 15),
    primary key (rol)
);

load data infile '/Users/Shared/result_final_vc_v3.csv'
into table av30_alges.predios_50000
character set latin1
fields terminated by ',' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    @rol,
    num_pisos,
    unidades_en_bc,
    vuc_alges,
    zona_norte,
    zona_centro,
    zona_sur,
    zona_austral,
    altura,
    calidad_dummy,
    calidad,
    mtrl_acero,
    mtrl_adobe,
    mtrl_albanileria,
    mtrl_hormigon,
    mtrl_madera,
    mtrl_prefabricado,
    cons_0_1979,
    cons_1980_1999,
    cons_2000_2009,
    cons_2010_,
    dest_bodega_hab,
    dest_comercio,
    dest_equipamiento,
    dest_estacionamiento,
    dest_habitacional,
    dest_oficina,
    dest_otros,
    dest_productivo,
    vc_alges,
    vc_simple,
    p1,
    p2
)
set rol = lpad(@rol, 15, '0');

create table av30_alges.predios_50000_num_lineas as
select p5.rol,
       count(*) num_lineas
  from av30_alges.predios_50000 p5
  join av30_catastro.catastro c
        on c.eac = '19'
       and c.activo = 1 
  join av30_catastro.linea l
        on l.id_catastro = c.id
       and l.rol = p5.rol
       and l.tipo_construccion = 1
 group by 1;

alter table av30_alges.predios_50000_num_lineas
  add primary key (rol);

create table av30_alges.predios_50000_lineas as
select s.id as id_proceso,
       p.rol,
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
  join av30_alges.predios_50000 pa 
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

insert into av30_alges.predios_50000_lineas(
       id_proceso,
       rol,
       tipo,
       tiene_bien_comun,
       piso_maximo,
       piso_maximo_corregido,
       unidades_en_bc,
       num_linea,
       superficie,
       ano_construccion,
       cod_clase,
       calidad,
       vc_alges,
       vc_ms,
       valor_unitario
)
select s.id as id_proceso,
       p.rol,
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
  join av30_alges.predios_50000 pa 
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
   and s.simulacion = 48;

alter table av30_alges.predios_50000_lineas
  add primary key (id_proceso, rol, num_linea);

alter table av30_alges.predios_50000_lineas
  add situacion varchar(500);

select situacion,
       count(*)
  from av30_alges.predios_50000_lineas
 group by 1
 order by 2 desc;

update av30_alges.predios_50000_lineas
   set situacion = 'iguales'
 where abs(vc_alges - vc_ms) < 0.00001;

update av30_alges.predios_50000_lineas r
   set r.situacion = 'iguales, con mas de una linea de construccion'
 where r.situacion = 'iguales'
   and exists (select 1
                 from av30_catastro.linea l
				where l.id_catastro = 13
                  and l.rol = r.rol
                  and l.tipo_construccion = 1
                  and l.num_linea <> r.num_linea); 

update av30_alges.predios_50000_lineas r
  join av30_alges.predios_50000_lineas l
        on l.rol = r.rol
       and l.situacion = 'iguales'
   set r.situacion = 'varias lineas, otra linea representante'
 where r.situacion is null;

update av30_alges.predios_50000_lineas r
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 45
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_alges.predios_50000 pa 
        on pa.rol = r.rol
   set r.situacion = 'dif en probabilidades'    
 where r.situacion is null
   and abs(vu.prb_clase1 - pa.p1) > 0.000001;

update av30_alges.predios_50000_lineas r
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 45
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_alges.predios_50000 pa 
        on pa.rol = r.rol
  join av30_simulacion.linea_construccion_ml l
        on l.id_proceso = s.id
       and l.rol = r.rol
       and l.num_linea = r.num_linea
   set r.situacion = 'dif en probabilidades: dif en calidad'
 where r.situacion = 'dif en probabilidades'
   and l.calidad <> pa.calidad;

update av30_alges.predios_50000_lineas r
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 45
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_alges.predios_50000 pa 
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
  join av30_alges.predios_50000_lineas r
        on r.situacion is null
  join av30_simulacion.linea_construccion_valor_unitario_ml vu
        on vu.id_proceso = s.id
       and vu.rol = r.rol
       and vu.num_linea = r.num_linea
  join av30_alges.predios_50000 pa 
        on pa.rol = r.rol
  join av30_simulacion.linea_construccion_ml l
        on l.id_proceso = s.id
       and l.rol = r.rol
       and l.num_linea = r.num_linea
 where s.eac = '19'
   and s.simulacion = 45
 order by 1, 2;

-- 10/dic/2025:

select r.rol,
       r.num_linea,
       ml.num_pisos piso_maximo_sii,
       pa.num_pisos piso_maximo_alges,
       p.piso_maximo piso_maximo_catastro
  from av30_alges.predios_50000_lineas r
  join av30_alges.predios_50000 pa
        on pa.rol = r.rol
  join av30_proceso.proceso s
        on s.eac = '19' 
       and s.simulacion = 46
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = r.rol 
  join av30_simulacion.linea_construccion_ml ml 
        on ml.id_proceso = s.id_avaluo
       and ml.rol = r.rol
       and ml.num_linea = r.num_linea
 where r.situacion = 'dif en num pisos'
   and ml.num_pisos = p.piso_maximo; -- para omitir casos de piso maximo corregido en calculo SII

select r.rol,
       r.num_linea,
       l.calidad calidad_catastro,
       pa.calidad calidad_alges,
       pa.calidad_dummy calidad_dummy_alges,
       ml.calidad calidad_sii,
       ml.calidad_dummy calidad_dummy_sii
  from av30_alges.predios_50000_lineas r
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 46 
  join av30_catastro.linea l 
        on l.id_catastro = 13
       and l.rol = r.rol
       and l.tipo_construccion = 1
       and l.num_linea = r.num_linea
  join av30_catastro.linea l0
        on l0.id_catastro = 12
       and l0.rol = r.rol
       and l0.tipo_construccion = 1
       and l0.num_linea = r.num_linea
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = s.id 
       and ml.rol = r.rol
       and ml.num_linea = r.num_linea
  join av30_alges.predios_50000 pa 
        on pa.rol = r.rol
 where r.situacion = 'dif en probabilidades: dif en calidad'
 order by 1, 2;

alter table av30_alges.predios_50000_lineas add situacion_a varchar(500);

update av30_alges.predios_50000_lineas
   set situacion_a = 'iguales' 
 where situacion_a is null
   and situacion like 'iguales%';

update av30_alges.predios_50000_lineas
   set situacion_a = 'iguales' 
 where situacion_a is null
   and situacion = 'varias lineas, otra linea representante';

update av30_alges.predios_50000_lineas
   set situacion_a = situacion
 where situacion_a is null
   and situacion = 'dif en num pisos';

update av30_alges.predios_50000_lineas
   set situacion_a = 'dif en zona'
 where situacion_a is null
   and situacion like '%dif en zona%';

update av30_alges.predios_50000_lineas
   set situacion_a = 'dif en construccion'
 where situacion_a is null
   and situacion like '%dif en construccion%';

update av30_alges.predios_50000_lineas
   set situacion_a = 'dif en destino'
 where situacion_a is null
   and situacion like '%dif en destino%';

update av30_alges.predios_50000_lineas
   set situacion_a = 'dif en material'
 where situacion_a is null
   and situacion like '%dif en material%';

update av30_alges.predios_50000_lineas
   set situacion_a = 'dif en unidades en bc'
 where situacion_a is null
   and situacion like '%dif en unidades en bc%';

update av30_alges.predios_50000_lineas
   set situacion_a = 'dif en num pisos'
 where situacion_a is null
   and situacion like '%dif en num pisos%';

update av30_alges.predios_50000_lineas
   set situacion_a = 'dif en calidad'
 where situacion_a is null
   and situacion like '%dif en calidad%';

select r.rol,
       r.num_linea,
       l.cod_clase,
       pa.mtrl_acero,
       pa.mtrl_adobe,
       pa.mtrl_albanileria,
       pa.mtrl_hormigon,
       pa.mtrl_madera,
       pa.mtrl_prefabricado,
       ml.mtrl_acero
  from av30_alges.predios_50000_lineas r
  join av30_alges.predios_50000 pa
        on pa.rol = r.rol
  join av30_proceso.proceso s
        on s.eac = '19' 
	   and s.simulacion = 46
  join av30_catastro.predio p12
        on p12.id_catastro = 12
       and p12.rol = r.rol 
  join av30_catastro.predio p13
        on p13.id_catastro = 13
       and p13.rol = r.rol 
  join av30_catastro.linea l
        on l.id_catastro = p13.id_catastro
       and l.rol = p13.rol
       and l.tipo_construccion = 1
       and l.num_linea = r.num_linea
  join av30_simulacion.linea_construccion_ml ml 
        on ml.id_proceso = s.id_avaluo
       and ml.rol = r.rol
       and ml.num_linea = r.num_linea
 where r.situacion_a = 'dif en material'
   and l.cod_clase in ('A', 'G', 'GA', 'OA');

select r.rol,
       r.num_linea,
       l.ano_construccion,
       pa.cons_0_1979,
       pa.cons_1980_1999,
       pa.cons_2000_2009,
       pa.cons_2010_,
       ml.cons_1980_1999
  from av30_alges.predios_50000_lineas r
  join av30_alges.predios_50000_num_lineas n 
        on n.rol = r.rol
       and n.num_lineas = 1 
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 46 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = r.rol
       and l.tipo_construccion = 1
       and l.num_linea = r.num_linea
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = s.id 
       and ml.rol = r.rol
       and ml.num_linea = r.num_linea
  join av30_alges.predios_50000 pa 
        on pa.rol = r.rol
 where r.situacion_a = 'dif en año construccion'
   and coalesce(l.ano_construccion, 0) between 2000 and 2009 
 order by 1, 2;

-- 11/dic/2025

create table av30_alges.bien_comun_50000 as
select distinct b.rol
  from av30_alges.predios_50000_lineas r
  join av30_catastro.bien_comun bc
        on bc.id_catastro between 12 and 13
       and bc.rol_predio = r.rol 
  join av30_catastro.predio b
        on b.id_catastro = bc.id_catastro
       and b.rol = bc.rol_bien_comun
       and b.tipo = 'BC'
 where r.situacion_a = 'dif en unidades en bc';

alter table av30_alges.bien_comun_50000 add primary key(rol);

alter table av30_alges.bien_comun_50000 add unidades_c12 int;
alter table av30_alges.bien_comun_50000 add unidades_c13 int;

update av30_alges.bien_comun_50000 b
  join av30_catastro_ext.unidades_bc ubc12
        on ubc12.id_catastro = 12
       and ubc12.rol = b.rol
   set b.unidades_c12 = ubc12.num_unidades;

update av30_alges.bien_comun_50000 b
  join av30_catastro_ext.unidades_bc ubc13
        on ubc13.id_catastro = 13
       and ubc13.rol = b.rol
   set b.unidades_c13 = ubc13.num_unidades;

-- verificacion
select *
  from (
select b.rol,
       b.unidades_c13,
       count(p.rol) cnt
  from av30_alges.bien_comun_50000 b
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 13
       and bc.rol_bien_comun = b.rol
  left join av30_catastro.predio p 
        on p.id_catastro = bc.id_catastro
       and p.rol = bc.rol_predio
       and p.tiene_bien_comun = 1
 group by 1, 2) t
 where unidades_c13 <> cnt;

-- registro unidades bc para catastro 12 (pendiente automatizar)
insert into av30_catastro_ext.unidades_bc (
       id_catastro,
       rol,
       tipo,
       num_unidades
)
select p.id_catastro,
       p.rol,
       p.tipo,
       count(*)
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_bien_comun = p.rol
  join av30_catastro.predio u 
        on u.id_catastro = p.id_catastro
       and u.rol = bc.rol_predio
       and u.tiene_bien_comun = 1
 where p.id_catastro = 12
   and p.tipo = 'BC'
 group by 1, 2, 3;

insert into av30_catastro_ext.unidades_bc (
       id_catastro,
       rol,
       tipo,
       num_unidades
)
select p.id_catastro,
       p.rol,
       p.tipo,
       sum(ubc.num_unidades)
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_predio = p.rol
  join av30_catastro_ext.unidades_bc ubc 
        on ubc.id_catastro = p.id_catastro
       and ubc.rol = bc.rol_bien_comun 
 where p.id_catastro = 12
   and p.tiene_bien_comun = 1
 group by 1, 2, 3;

-- 12/dic/2025

select r.rol,
       pa.unidades_en_bc,
       ml.unidades_en_bc
  from av30_alges.predios_50000_lineas r
  join av30_alges.predios_50000_num_lineas n 
        on n.rol = r.rol
       and n.num_lineas = 1 
  join av30_proceso.proceso s
        on s.eac = '19'
       and s.simulacion = 46 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = r.rol
       and l.tipo_construccion = 1
       and l.num_linea = r.num_linea
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = s.id 
       and ml.rol = r.rol
       and ml.num_linea = r.num_linea
  join av30_alges.predios_50000 pa 
        on pa.rol = r.rol
 where r.situacion_a = 'dif en unidades en bc'
 order by 1, 2;

insert into av30_alges.predios_50000_lineas(
       id_proceso,
       rol,
       tipo,
       tiene_bien_comun,
       piso_maximo,
       piso_maximo_corregido,
       unidades_en_bc,
       num_linea,
       superficie,
       ano_construccion,
       cod_clase,
       calidad,
       vc_alges,
       vc_ms,
       valor_unitario
)
select s.id as id_proceso,
       p.rol,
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
  join av30_alges.predios_50000 pa 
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
   and s.simulacion = 47;

select count(*)
  from av30_alges.predios_50000_lineas p5l
  join av30_alges.predios_50000_num_lineas n
        on n.rol = p5l.rol
       and n.num_lineas = 1 
  join av30_alges.predios_50000 p5
        on p5.rol = p5l.rol
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = p5l.id_proceso
       and ml.rol = p5l.rol
       and ml.num_linea = p5l.num_linea
       and (
           p5.cons_0_1979 <> ml.cons_0_1979
        or p5.cons_1980_1999 <> ml.cons_1980_1999
        or p5.cons_2000_2009 <> ml.cons_2000_2009
        or p5.cons_2010_ <> ml.cons_2010_
       )    
 where p5l.situacion is null; 

select count(*)
  from av30_alges.predios_50000_lineas p5l
  join av30_alges.predios_50000_num_lineas n
        on n.rol = p5l.rol
       and n.num_lineas = 1 
  join av30_alges.predios_50000 p5
        on p5.rol = p5l.rol
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = p5l.id_proceso
       and ml.rol = p5l.rol
       and ml.num_linea = p5l.num_linea
       and (
           p5.zona_norte <> ml.zona_norte
        or p5.zona_centro <> ml.zona_centro
        or p5.zona_sur <> ml.zona_sur
        or p5.zona_austral <> ml.zona_austral
       )    
 where p5l.situacion is null; 

select count(*)
  from av30_alges.predios_50000_lineas p5l
  join av30_alges.predios_50000_num_lineas n
        on n.rol = p5l.rol
       and n.num_lineas = 1 
  join av30_alges.predios_50000 p5
        on p5.rol = p5l.rol
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = p5l.id_proceso
       and ml.rol = p5.rol
       and (ml.calidad <> p5.calidad or ml.calidad_dummy <> p5.calidad_dummy)
 where p5l.situacion is null; 

select count(*)
  from av30_alges.predios_50000_lineas p5l
  join av30_alges.predios_50000_num_lineas n
        on n.rol = p5l.rol
       and n.num_lineas = 1 
  join av30_alges.predios_50000 p5
        on p5.rol = p5l.rol
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = p5l.id_proceso
       and ml.rol = p5.rol
       and coalesce(ml.unidades_en_bc, 1) <> coalesce(p5.unidades_en_bc, 1)
 where p5l.situacion is null; 

select count(*)
  from av30_alges.predios_50000_lineas p5l
  join av30_alges.predios_50000_num_lineas n
        on n.rol = p5l.rol
       and n.num_lineas = 1 
  join av30_alges.predios_50000 p5
        on p5.rol = p5l.rol
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = p5l.id_proceso
       and ml.rol = p5.rol
       and (ml.dest_bodega_habitacional <> p5.dest_bodega_hab
         or ml.dest_comercio <> p5.dest_comercio
         or ml.dest_equipamiento <> p5.dest_equipamiento
         or ml.dest_estacionamiento <> p5.dest_estacionamiento
         or ml.dest_habitacional <> p5.dest_habitacional
         or ml.dest_oficina <> p5.dest_oficina
         or ml.dest_otros <> p5.dest_otros
         or ml.dest_productivo <> p5.dest_productivo
       )
 where p5l.situacion is null; 

-- 15/dic/2025

select p.cod_destino,
       p5l.superficie,
       l.superficie,
       p5.dest_bodega_hab,
       p5.dest_productivo,
       ml.dest_bodega_habitacional,
       ml.dest_productivo,
       count(*)
  from av30_proceso.proceso s
  join av30_alges.predios_50000_lineas p5l
        on p5l.id_proceso = s.id
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = p5l.rol 
  join av30_general.comuna cm
        on cm.codigo = p.cod_comuna
  join av30_alges.predios_50000_num_lineas n
        on n.rol = p5l.rol
       and n.num_lineas = 1 
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = p5l.rol
       and l.tipo_construccion = 1
       and l.num_linea = p5l.num_linea
  join av30_alges.predios_50000 p5
        on p5.rol = p5l.rol
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = p5l.id_proceso
       and ml.rol = p5l.rol
       and ml.num_linea = p5l.num_linea
       and (ml.dest_bodega_habitacional <> p5.dest_bodega_hab
         or ml.dest_comercio <> p5.dest_comercio
         or ml.dest_equipamiento <> p5.dest_equipamiento
         or ml.dest_estacionamiento <> p5.dest_estacionamiento
         or ml.dest_habitacional <> p5.dest_habitacional
         or ml.dest_oficina <> p5.dest_oficina
         or ml.dest_otros <> p5.dest_otros
         or ml.dest_productivo <> p5.dest_productivo
         )
 where s.eac = '19'
   and s.simulacion = 47
   -- and p.cod_destino = 'L'
 group by 1, 2, 3, 4, 5, 6, 7;
 
select p.rol,
       p5l.num_linea,
       p.cod_destino,
       p5l.superficie,
       p5.dest_bodega_hab,
       p5.dest_productivo,
       ml.dest_bodega_habitacional,
       ml.dest_productivo
  from av30_proceso.proceso s
  join av30_alges.predios_50000_lineas p5l
        on p5l.id_proceso = s.id
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = p5l.rol 
  join av30_general.comuna cm
        on cm.codigo = p.cod_comuna
  join av30_alges.predios_50000_num_lineas n
        on n.rol = p5l.rol
       and n.num_lineas = 1 
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = p5l.rol
       and l.tipo_construccion = 1
       and l.num_linea = p5l.num_linea
  join av30_alges.predios_50000 p5
        on p5.rol = p5l.rol
  join av30_simulacion.linea_construccion_ml ml
        on ml.id_proceso = p5l.id_proceso
       and ml.rol = p5l.rol
       and ml.num_linea = p5l.num_linea
       and (ml.dest_bodega_habitacional <> p5.dest_bodega_hab
         or ml.dest_comercio <> p5.dest_comercio
         or ml.dest_equipamiento <> p5.dest_equipamiento
         or ml.dest_estacionamiento <> p5.dest_estacionamiento
         or ml.dest_habitacional <> p5.dest_habitacional
         or ml.dest_oficina <> p5.dest_oficina
         or ml.dest_otros <> p5.dest_otros
         or ml.dest_productivo <> p5.dest_productivo
         )
 where s.eac = '19'
   and s.simulacion = 47
   -- and p.cod_destino = 'L'
 order by 1, 2;
