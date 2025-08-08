-- datos Issis
insert into avaluo30.variacion_comuna (
    simulacion,
    cod_comuna,
    avaluo_vigente,
    avaluo_simulacion,
    cuota1_vigente,
    cuota1_simulacion
)
select s.simulacion,
       p.cod_comuna,
       coalesce(sum(p.avaluo), 0),
       coalesce(sum(a.avaluo), 0),
       coalesce(sum(round(c.total / coalesce(ipcc.factor_actualizacion, 1))), 0),
       coalesce(sum(cs.total), 0)
  from av30_proceso.proceso s 
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.predio ps 
        on ps.id_proceso = s.id_avaluo 
       and ps.rol = p.rol
       and ps.es_futuro = 0
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id 
       and a.rol = p.rol  
  left join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id 
       and c.rol = p.rol 
       and c.num_cuota = 1
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
 where s.simulacion = 1
 group by s.simulacion,
       p.cod_comuna;

-- verificacion
select (sum(s1.avaluo_simulacion) / sum(s1.avaluo_vigente) - 1) * 100 as var_avaluo1, 
       case when sum(s1.cuota1_vigente) > 0
            then (sum(s1.cuota1_simulacion) / sum(s1.cuota1_vigente) - 1) * 100
            else 0
       end var_giro1,
       (sum(s2.avaluo_simulacion) / sum(s2.avaluo_vigente) - 1) * 100 as var_avaluo2, 
       case when sum(s2.cuota1_vigente) > 0
            then (sum(s2.cuota1_simulacion) / sum(s2.cuota1_vigente) - 1) * 100
            else 0
       end var_giro2,
       (sum(s3.avaluo_simulacion) / sum(s3.avaluo_vigente) - 1) * 100 as var_avaluo3, 
       case when sum(s3.cuota1_vigente) > 0
            then (sum(s3.cuota1_simulacion) / sum(s3.cuota1_vigente) - 1) * 100
            else 0
       end var_giro3,
       (sum(s4.avaluo_simulacion) / sum(s4.avaluo_vigente) - 1) * 100 as var_avaluo4, 
       case when sum(s4.cuota1_vigente) > 0
            then (sum(s4.cuota1_simulacion) / sum(s4.cuota1_vigente) - 1) * 100
            else 0
       end var_giro4,
       (sum(s5.avaluo_simulacion) / sum(s5.avaluo_vigente) - 1) * 100 as var_avaluo5, 
       case when sum(s5.cuota1_vigente) > 0
            then (sum(s5.cuota1_simulacion) / sum(s5.cuota1_vigente) - 1) * 100
            else 0
       end var_giro5,
       (sum(s6.avaluo_simulacion) / sum(s6.avaluo_vigente) - 1) * 100 as var_avaluo6, 
       case when sum(s6.cuota1_vigente) > 0
            then (sum(s6.cuota1_simulacion) / sum(s6.cuota1_vigente) - 1) * 100
            else 0
       end var_giro6,
       (sum(s7.avaluo_simulacion) / sum(s7.avaluo_vigente) - 1) * 100 as var_avaluo7, 
       case when sum(s7.cuota1_vigente) > 0
            then (sum(s7.cuota1_simulacion) / sum(s7.cuota1_vigente) - 1) * 100
            else 0
       end var_giro7,
       (sum(s8.avaluo_simulacion) / sum(s8.avaluo_vigente) - 1) * 100 as var_avaluo8, 
       case when sum(s8.cuota1_vigente) > 0
            then (sum(s8.cuota1_simulacion) / sum(s8.cuota1_vigente) - 1) * 100
            else 0
       end var_giro8,
       (sum(s9.avaluo_simulacion) / sum(s9.avaluo_vigente) - 1) * 100 as var_avaluo9, 
       case when sum(s9.cuota1_vigente) > 0
            then (sum(s9.cuota1_simulacion) / sum(s9.cuota1_vigente) - 1) * 100
            else 0
       end var_giro9
  from avaluo30.variacion_comuna s1
  join avaluo30.variacion_comuna s2
        on s2.simulacion = 2
       and s2.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s3
        on s3.simulacion = 3
       and s3.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s4
        on s4.simulacion = 4
       and s4.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s5
        on s5.simulacion = 5
       and s5.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s6
        on s6.simulacion = 6
       and s6.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s7
        on s7.simulacion = 7
       and s7.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s8
        on s8.simulacion = 8
       and s8.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s9
        on s9.simulacion = 9
       and s9.cod_comuna = s1.cod_comuna 
 where s1.simulacion = 1;

-- export Issis
select 'cod_direccion_regional',
       'nombre_direccion_regional',
       'conara',
       'nombre_comuna',
       'var_avaluo_sim1',
       'var_giro_sim1',
       'var_avaluo_sim2',
       'var_giro_sim2',
       'var_avaluo_sim3',
       'var_giro_sim3',
       'var_avaluo_sim4',
       'var_giro_sim4',
       'var_avaluo_sim5',
       'var_giro_sim5',
       'var_avaluo_sim6',
       'var_giro_sim6',
       'var_avaluo_sim7',
       'var_giro_sim7',
       'var_avaluo_sim8',
       'var_giro_sim8',
       'var_avaluo_sim9',
       'var_giro_sim9'
 union all (
select dr.codigo cod_direccion_regional,
       dr.nombre nombre_direccion_regional,
       c.codigo conara,
       c.nombre nombre_comuna,
       (s1.avaluo_simulacion / s1.avaluo_vigente - 1) * 100 as var_avaluo1, 
       case when s1.cuota1_vigente > 0
            then (s1.cuota1_simulacion / s1.cuota1_vigente - 1) * 100
            else 0
       end var_giro1,
       (s2.avaluo_simulacion / s2.avaluo_vigente - 1) * 100 as var_avaluo2, 
       case when s2.cuota1_vigente > 0
            then (s2.cuota1_simulacion / s2.cuota1_vigente - 1) * 100
            else 0
       end var_giro2,
       (s3.avaluo_simulacion / s3.avaluo_vigente - 1) * 100 as var_avaluo3, 
       case when s3.cuota1_vigente > 0
            then (s3.cuota1_simulacion / s3.cuota1_vigente - 1) * 100
            else 0
       end var_giro3,
       (s4.avaluo_simulacion / s4.avaluo_vigente - 1) * 100 as var_avaluo4, 
       case when s4.cuota1_vigente > 0
            then (s4.cuota1_simulacion / s4.cuota1_vigente - 1) * 100
            else 0
       end var_giro4,
       (s5.avaluo_simulacion / s5.avaluo_vigente - 1) * 100 as var_avaluo5, 
       case when s5.cuota1_vigente > 0
            then (s5.cuota1_simulacion / s5.cuota1_vigente - 1) * 100
            else 0
       end var_giro5,
       (s6.avaluo_simulacion / s6.avaluo_vigente - 1) * 100 as var_avaluo6, 
       case when s6.cuota1_vigente > 0
            then (s6.cuota1_simulacion / s6.cuota1_vigente - 1) * 100
            else 0
       end var_giro6,
       (s7.avaluo_simulacion / s7.avaluo_vigente - 1) * 100 as var_avaluo7, 
       case when s7.cuota1_vigente > 0
            then (s7.cuota1_simulacion / s7.cuota1_vigente - 1) * 100
            else 0
       end var_giro7,
       (s8.avaluo_simulacion / s8.avaluo_vigente - 1) * 100 as var_avaluo8, 
       case when s8.cuota1_vigente > 0
            then (s8.cuota1_simulacion / s8.cuota1_vigente - 1) * 100
            else 0
       end var_giro8,
       (s9.avaluo_simulacion / s9.avaluo_vigente - 1) * 100 as var_avaluo9, 
       case when s9.cuota1_vigente > 0
            then (s9.cuota1_simulacion / s9.cuota1_vigente - 1) * 100
            else 0
       end var_giro9
  from avaluo30.variacion_comuna s1
  join av30_general.comuna c 
        on c.codigo = s1.cod_comuna 
  join av30_general.direccion_regional dr
        on dr.codigo = c.cod_direccion_regional
  join avaluo30.variacion_comuna s2
        on s2.simulacion = 2
       and s2.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s3
        on s3.simulacion = 3
       and s3.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s4
        on s4.simulacion = 4
       and s4.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s5
        on s5.simulacion = 5
       and s5.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s6
        on s6.simulacion = 6
       and s6.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s7
        on s7.simulacion = 7
       and s7.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s8
        on s8.simulacion = 8
       and s8.cod_comuna = s1.cod_comuna 
  join avaluo30.variacion_comuna s9
        on s9.simulacion = 9
       and s9.cod_comuna = s1.cod_comuna 
 where s1.simulacion = 1
 order by dr.codigo, c.codigo)
  into outfile '/Users/Shared/variacion_simulaciones.csv'
fields terminated by ';' 
 lines terminated by '\n';

-- datos Rodrigo
select 'simulacion',
       'rol',
       'avaluo_vigente',
       'avaluo_simulacion',
       'cuota1_vigente',
       'cuota1_simulacion'
 union all (
select round(s.simulacion),
       r.rol,
       p.avaluo,
       a.avaluo,
       round(coalesce(c.total, 0) / coalesce(ipcc.factor_actualizacion, 1)),
       coalesce(cs.total, 0)
  from avaluo30.roles_nacional r
  join av30_proceso.proceso s 
        on s.simulacion in (1, 2, 3, 4, 5, 6, 7, 8, 9)
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = r.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
       and a.rol = r.rol
  left join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id 
       and c.rol = r.rol 
       and c.num_cuota = 1
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = r.rol 
       and cs.cuota = 1
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
 order by 1, 2)
  into outfile '/Users/Shared/avaluo_simulaciones_01_09.csv'
fields terminated by ';' 
 lines terminated by '\n';

select 'simulacion',
       'rol',
       'avaluo_vigente',
       'avaluo_simulacion',
       'cuota1_vigente',
       'cuota1_simulacion'
 union all (
select round(s.simulacion),
       p.rol,
       p.avaluo,
       a.avaluo,
       round(coalesce(c.total, 0) / coalesce(ipcc.factor_actualizacion, 1)),
       coalesce(cs.total, 0)
  from av30_proceso.proceso s 
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
       and a.rol = p.rol
  left join av30_catastro.cuota c 
        on c.id_catastro_cuota = cc.id 
       and c.rol = p.rol 
       and c.num_cuota = 1
  left join av30_simulacion.cuota_semestral cs 
        on cs.id_proceso = s.id 
       and cs.rol = p.rol 
       and cs.cuota = 1
  left join av30_general.cambio_moneda ipcc
        on ipcc.moneda1 = 20221 
       and ipcc.moneda2 = cc.moneda
  where s.simulacion between 0 and 9
 order by 1, 2)
  into outfile '/Users/Shared/avaluo_simulaciones_01_09.csv'
fields terminated by ';' 
 lines terminated by '\n';

-- lo que sigue paso de la tabla av30_catastro.muestra
-- a av30_simulacion.cp_predio, TODO: corregir!

-- muestra inicial de 200.000 predios
insert into av30_catastro.muestra (
       id_catastro,
       rol
)
select c.id,
       p.rol
  from av30_catastro.catastro c 
  join av30_catastro.predio p 
        on p.id_catastro = c.id
 where c.id = 12
 order by rand()
 limit 200000; 

-- se completa muestra con padres que faltan
insert into av30_catastro.muestra (
       id_catastro,
       rol
)
select distinct
       m.id_catastro,
       p.rol
  from av30_catastro.muestra m
  join av30_catastro.predio h
        on h.id_catastro = m.id_catastro 
       and h.rol = m.rol
       and h.tipo = 'PA'
  join av30_catastro.predio p
        on p.id_catastro = m.id_catastro 
       and p.tipo = 'RP'
       and p.rol = h.rol_padre
  left join av30_catastro.muestra mp
        on mp.id_catastro = m.id_catastro 
       and mp.rol = p.rol
 where m.id_catastro = 12
   and mp.rol is null; 

-- se completa muestra con hijos de padres
insert into av30_catastro.muestra (
       id_catastro,
       rol
)
select m.id_catastro,
       h.rol
  from av30_catastro.muestra m
  join av30_catastro.predio p 
        on p.id_catastro = m.id_catastro 
       and p.rol = m.rol
       and p.tipo = 'RP'
  join av30_catastro.predio h
        on h.id_catastro = m.id_catastro 
       and h.tipo = 'PA'
       and h.rol_padre = m.rol
  left join av30_catastro.muestra mh
        on mh.id_catastro = m.id_catastro 
       and mh.rol = h.rol
 where m.id_catastro = 12
   and mh.rol is null; 

-- se completa muestra con bienes comunes
insert into av30_catastro.muestra (
       id_catastro,
       rol
)
select distinct
       m.id_catastro,
       pbc.rol
  from av30_catastro.muestra m
  join av30_catastro.predio p 
        on p.id_catastro = m.id_catastro 
       and p.rol = m.rol
       and p.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = m.id_catastro 
       and bc.rol_predio = p.rol
  join av30_catastro.predio pbc 
        on pbc.id_catastro = m.id_catastro 
	   and pbc.rol = bc.rol_bien_comun
  left join av30_catastro.muestra mbc 
        on mbc.id_catastro = m.id_catastro 
	   and mbc.rol = pbc.rol
 where m.id_catastro = 12
   and mbc.rol is null;

-- se completa con 5 predios de comunas faltantes
insert into av30_catastro.muestra (
       id_catastro,
       rol
)
select p.id_catastro,
       p.rol
  from av30_catastro.predio p
  join av30_general.comuna c
        on c.codigo = p.cod_comuna
 where p.id_catastro = 12
   and p.tipo = 'RI'
   and not exists (
select 1
  from av30_catastro.muestra m
  join av30_catastro.predio p 
        on p.id_catastro = m.id_catastro 
       and p.rol = m.rol
       and p.cod_comuna = c.codigo
 where m.id_catastro = 12)
 limit 5;

-- control optimizacion:

-- avance
select itu.id,
       itu.num_pisos,
       count(*)
  from av30_simulacion.proceso_opt_factor_pisos opt
  join av30_simulacion.iter_tune itu 
        on itu.id_proceso_opt_factor_pisos = opt.id
  join av30_simulacion.iter_tune_param ipa 
        on ipa.id_iter_tune = itu.id
 where opt.id = 5
 group by 1, 2
 order by 1;

commit;

-- optimizacion: factores y predios cercanos
select ipa.iteracion,
       case when ipa.factor1 > 0 then ipa.factor1 else null end factor1,
       case when ipa.factor2 > 0 then ipa.factor2 else null end factor2,
       case when ipa.factor3 > 0 then ipa.factor3 else null end factor3,
       case when ipa.factor4 > 0 then ipa.factor4 else null end factor4,
       case when ipa.factor5 > 0 then ipa.factor5 else null end factor5,
       sum(case when ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.3 then 1 else 0 end) rango_bajo,
       sum(case when 0.3  < ipp.avaluo_simulacion / ipp.avaluo_muestra and ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.42 then 1 else 0 end) rango_medio_bajo,
       sum(case when 0.42 < ipp.avaluo_simulacion / ipp.avaluo_muestra and ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.78 then 1 else 0 end) en_rango,
       sum(case when 0.78 < ipp.avaluo_simulacion / ipp.avaluo_muestra and ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.9  then 1 else 0 end) rango_medio_alto,
       sum(case when 0.9  < ipp.avaluo_simulacion / ipp.avaluo_muestra then 1 else 0 end) rango_alto
  from av30_simulacion.proceso_opt_factor_pisos opt
  join av30_simulacion.iter_tune itu 
        on itu.id_proceso_opt_factor_pisos = opt.id
  join av30_simulacion.iter_tune_param ipa 
        on ipa.id_iter_tune = itu.id
  join av30_simulacion.iter_tune_param_predio ipp 
        on ipp.id_proceso = ipa.id_proceso
 where opt.id = 5
   and itu.num_pisos = 7
 group by 1, 2, 3, 4, 5, 6
 order by 9 desc, 1;

-- # predios
select count(*)
  from av30_simulacion.proceso_opt_factor_pisos opt
  join av30_simulacion.iter_tune itu 
        on itu.id_proceso_opt_factor_pisos = opt.id
  join av30_simulacion.iter_tune_param ipa 
        on ipa.id_iter_tune = itu.id
	   and ipa.iteracion = 1
  join av30_simulacion.iter_tune_param_predio ipp 
        on ipp.id_proceso = ipa.id_proceso
 where opt.id = 5
   and itu.num_pisos = 3;

-- calidades
select case when calidad1 > 0 then calidad1 else '' end calidad1,
       case when calidad2 > 0 then calidad2 else '' end calidad2,
       case when calidad3 > 0 then calidad3 else '' end calidad3,
       case when calidad4 > 0 then calidad4 else '' end calidad4,
       case when calidad5 > 0 then calidad5 else '' end calidad5
  from (
select sum(case when l.calidad = 1 then 1 else 0 end) calidad1,
       sum(case when l.calidad = 2 then 1 else 0 end) calidad2,
       sum(case when l.calidad = 3 then 1 else 0 end) calidad3,
       sum(case when l.calidad = 4 then 1 else 0 end) calidad4,
       sum(case when l.calidad = 5 then 1 else 0 end) calidad5
  from av30_simulacion.proceso_opt_factor_pisos opt
  join av30_simulacion.iter_tune itu 
        on itu.id_proceso_opt_factor_pisos = opt.id
  join av30_simulacion.cp_predio cpp
        on cpp.id_conjunto_predios = itu.id_conjunto_predios
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = cpp.rol
       and l.tipo_construccion = 1
       and l.cod_clase = 'B'
 where opt.id = 5
   and itu.num_pisos = 3) t;

-- set optimos
update av30_simulacion.iter_tune_param p0
  join av30_simulacion.iter_tune itu
        on itu.id = p0.id_iter_tune
  join av30_simulacion.proceso_opt_factor_pisos opt
        on opt.id = itu.id_proceso_opt_factor_pisos
  left join av30_simulacion.iter_tune_param p1
        on p1.id_iter_tune = p0.id_iter_tune
       and p1.num_predios_avaluo_cercano > p0.num_predios_avaluo_cercano
   set p0.es_optimo = 1
 where opt.id = 5
   and p1.id_iter_tune is null;

-- resumen
select t.num_pisos,
       t.iteracion,
       case when c.calidad1 > 0 then c.calidad1 else '' end calidad1,
       t.factor1,
       case when c.calidad2 > 0 then c.calidad2 else '' end calidad2,
       t.factor2,
       case when c.calidad3 > 0 then c.calidad3 else '' end calidad3,
       t.factor3,
       case when c.calidad4 > 0 then c.calidad4 else '' end calidad4,
       t.factor4,
       case when c.calidad5 > 0 then c.calidad5 else '' end calidad5,
       t.factor5,
       t.rango_muy_bajo,
       t.rango_bajo,
       t.rango_esperado,
       t.rango_alto,
       t.rango_muy_alto,
       t.num_predios
  from (
select itu.num_pisos,
       ipa.iteracion,
       ipa.factor1,
       ipa.factor2,
       ipa.factor3,
       ipa.factor4,
       ipa.factor5,
       sum(case when ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.3 then 1 else 0 end) rango_muy_bajo,
       sum(case when 0.3  < ipp.avaluo_simulacion / ipp.avaluo_muestra and ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.42 then 1 else 0 end) rango_bajo,
       sum(case when 0.42 < ipp.avaluo_simulacion / ipp.avaluo_muestra and ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.78 then 1 else 0 end) rango_esperado,
       sum(case when 0.78 < ipp.avaluo_simulacion / ipp.avaluo_muestra and ipp.avaluo_simulacion / ipp.avaluo_muestra <= 0.9  then 1 else 0 end) rango_alto,
       sum(case when 0.9  < ipp.avaluo_simulacion / ipp.avaluo_muestra then 1 else 0 end) rango_muy_alto,
       count(*) num_predios
  from av30_simulacion.proceso_opt_factor_pisos opt
  join av30_simulacion.iter_tune itu 
        on itu.id_proceso_opt_factor_pisos = opt.id
  join av30_simulacion.iter_tune_param ipa 
        on ipa.id_iter_tune = itu.id
       and ipa.es_optimo = 1 
  join av30_simulacion.iter_tune_param_predio ipp
        on ipp.id_proceso = ipa.id_proceso
 where opt.id = 5
 group by 1, 2, 3, 4, 5, 6, 7) t
  join (
-- calidades
select itu.num_pisos,
       sum(case when l.calidad = 1 then 1 else 0 end) calidad1,
       sum(case when l.calidad = 2 then 1 else 0 end) calidad2,
       sum(case when l.calidad = 3 then 1 else 0 end) calidad3,
       sum(case when l.calidad = 4 then 1 else 0 end) calidad4,
       sum(case when l.calidad = 5 then 1 else 0 end) calidad5
  from av30_simulacion.proceso_opt_factor_pisos opt
  join av30_simulacion.iter_tune itu 
        on itu.id_proceso_opt_factor_pisos = opt.id
  join av30_simulacion.cp_predio cpp
        on cpp.id_conjunto_predios = itu.id_conjunto_predios
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = cpp.rol
       and l.tipo_construccion = 1
       and l.cod_clase = 'B'
 where opt.id = 5
 group by 1) c
        on c.num_pisos = t.num_pisos
 order by 1, 2;

-- estadisticas para una sim particular
select coalesce(p.piso_maximo, 1) num_pisos,
       sum(case when a.avaluo / 30996.73 / m.valor <= 0.3 then 1 else 0 end) rango_muy_bajo,
       sum(case when 0.3  < a.avaluo / 30996.73 / m.valor and a.avaluo / 30996.73 / m.valor <= 0.42 then 1 else 0 end) rango_bajo,
       sum(case when 0.42 < a.avaluo / 30996.73 / m.valor and a.avaluo / 30996.73 / m.valor <= 0.78 then 1 else 0 end) rango_esperado,
       sum(case when 0.78 < a.avaluo / 30996.73 / m.valor and a.avaluo / 30996.73 / m.valor <= 0.9  then 1 else 0 end) rango_alto,
       sum(case when 0.9  < a.avaluo / 30996.73 / m.valor then 1 else 0 end) rango_muy_alto,
       count(*)
       -- m.valor avaluo_muestra,
       -- a.avaluo / 30996.73 as avaluo_simulacion
  from av30_muestras.muestra m
  join av30_proceso.proceso s
        on s.simulacion = 13
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.rol = m.rol 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
       and a.rol = m.rol 
 group by 1
 order by 1;

select cod_comuna,
       cod_ah,
       descripcion,
       coalesce(piso_desde, '') piso_desde,
       coalesce(piso_hasta, '') piso_hasta,
       coalesce(factor, '') factor,
       num_predios_bc,
       num_predios_otros
  from avaluo30.ah_descartada_opt_coef_pisos
 order by cod_comuna,
       cod_ah
  into outfile '/Users/Shared/ah_descartadas.csv' 
fields terminated by ';' 
 lines terminated by '\n';

create table avaluo30.predio_descartado as
select distinct
       d.cod_comuna,
       d.cod_ah,
       p.rol,
       p.tipo
  from avaluo30.ah_descartada_opt_coef_pisos d
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.cod_comuna = d.cod_comuna
  join av30_catastro.linea l 
        on l.id_catastro = p.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
       and l.cod_ah = d.cod_ah;

alter table avaluo30.predio_descartado
  add primary key (rol);

-- completamos con padres
insert into  avaluo30.predio_descartado (
       cod_comuna,
       cod_ah,
       rol,
       tipo
)
select distinct
       p.cod_comuna,
       d.cod_ah,
       p.rol,
       p.tipo
  from avaluo30.predio_descartado d
  join av30_catastro.predio h
        on h.id_catastro = 12
       and h.rol = d.rol
  join av30_catastro.predio p
        on p.id_catastro = h.id_catastro 
       and p.tipo = 'RP'
       and p.rol = h.rol_padre
  left join avaluo30.predio_descartado dp
        on dp.rol = p.rol
 where d.tipo = 'PA'
   and dp.rol is null; 

-- completamos con copropiedades
insert into  avaluo30.predio_descartado (
       cod_comuna,
       cod_ah,
       rol,
       tipo
)
select distinct
       p.cod_comuna,
       d.cod_ah,
       p.rol,
       p.tipo
  from avaluo30.predio_descartado d
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 12
       and bc.rol_bien_comun = d.rol 
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = bc.rol_predio
       and p.tipo in ('RI', 'RP')
  left join avaluo30.predio_descartado dp 
        on dp.rol = p.rol
 where d.tipo = 'BC'
   and dp.rol is null; 

select distinct
       d.cod_comuna,
       d.cod_ah,
       d.rol,
       case d.tipo
           when 'BC' then 'bien comun'
           when 'PA' then 'hijo'
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           else ''
       end tipo,
       case when bc.rol_predio is not null then 1 else 0 end es_copropiedad,
       case when m.rol is not null then 1 else 0 end tiene_muestra
  from avaluo30.predio_descartado d
  left join av30_simulacion.cp_predio m
        on m.id_conjunto_predios = 1
       and m.rol = d.rol
       and d.tipo in ('RI', 'RP')
  left join av30_catastro.bien_comun bc 
        on bc.id_catastro = 12
       and bc.rol_predio = d.rol 
 order by 1, 2, 3
  into outfile '/Users/Shared/predios_descartados.csv' 
fields terminated by ';' 
 lines terminated by '\n';
