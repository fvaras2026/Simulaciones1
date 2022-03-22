-- lineas:

-- avaluo por simulacion y tipo de linea
select l.id_simulacion,
       l.tipo,
       count(*),
       sum(l.avaluo) avaluo
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol
 where p.ano_vigencia_desde < 2022
 group by l.id_simulacion,
       l.tipo
 order by 1, 2;

-- avaluo por simulacion y tipo de linea, lineas con mismo avaluo
select la.id_simulacion,
       la.tipo,
       count(*),
       sum(la.avaluo) avaluo
  from (select max(s1.id) id from simulacion s1 where s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where s2.origen = 'I') si
  join sim_predio p
        on p.id_simulacion = sa.id
       and p.ano_vigencia_desde < 2022
  join sim_linea la
        on la.id_simulacion = sa.id
       and la.rol = p.rol
  join sim_linea li
        on li.id_simulacion = si.id
       and li.rol = p.rol
       and li.tipo = la.tipo
       and li.num_linea = la.num_linea
       and li.avaluo = la.avaluo
 group by la.id_simulacion,
       la.tipo
 order by 1, 2;

-- avaluo por simulacion y tipo de linea, lineas con tolerancia 0.01% en dif avaluo
select la.id_simulacion,
       la.tipo,
       count(*),
       sum(la.avaluo) avaluo
  from (select max(s1.id) id from simulacion s1 where s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where s2.origen = 'I') si
  join sim_predio p
        on p.id_simulacion = sa.id
  join sim_linea la
        on la.id_simulacion = sa.id
       and la.rol = p.rol
  join sim_linea li
        on li.id_simulacion = si.id
       and li.rol = p.rol
       and li.tipo = la.tipo
       and li.num_linea = la.num_linea
       and (abs(li.avaluo - la.avaluo) < 1000 or
            abs(li.avaluo - la.avaluo) / greatest(li.avaluo, la.avaluo) < 0.0001
           ) 
 where p.ano_vigencia_desde < 2022
 group by la.id_simulacion,
       la.tipo
 order by 1, 2;

-- avaluo terreno excluyendo lineas con factores diferentes
select l.id_simulacion,
       l.tipo,
       count(*),
       sum(l.avaluo) avaluo
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol
       and l.tipo_terreno = 1
  left join diferencia d
        on d.rol = p.rol
       and d.tipo_linea = l.tipo 
       and d.num_linea = l.num_linea
       and d.dif_factores_terreno > 0
 where p.ano_vigencia_desde < 2022
   and d.rol is null
 group by l.id_simulacion,
       l.tipo
 order by 1, 2;

-- avaluo construccion excluyendo lineas con factores diferentes
select l.id_simulacion,
       l.tipo,
       count(*),
       sum(l.avaluo) avaluo
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol
       and l.tipo_construccion = 1
  left join diferencia d
        on d.rol = p.rol
       and d.tipo_linea = l.tipo 
       and d.num_linea = l.num_linea
       and d.dif_factores_construccion > 0
 where p.ano_vigencia_desde < 2022
   and d.rol is null
 group by l.id_simulacion,
       l.tipo
 order by 1, 2;


-- predios:

-- avaluo total y exento por simulacion
select id_simulacion,
       count(*),
       sum(p.avaluo_total) avaluo,
       sum(p.avaluo_exento) avaluo_exento
  from sim_predio p
 where p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
 group by id_simulacion
 order by 1;

-- avaluo total y exento por simulacion, excluyendo diferencias en avaluo lineas
select id_simulacion,
       count(*),
       sum(p.avaluo_total) avaluo,
       sum(p.avaluo_exento) avaluo_exento
  from sim_predio p
  left join diferencia d
        on d.rol = p.rol
       and d.dif_terreno + d.dif_construccion > 0
 where p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
   and d.rol is null
 group by id_simulacion
 order by 1;

-- avaluo total y exento por simulacion, excluyendo diferencias en avaluo predios
select id_simulacion,
       count(*),
       sum(p.avaluo_total) avaluo,
       sum(p.avaluo_exento) avaluo_exento
  from sim_predio p
  left join diferencia d
        on d.rol = p.rol
       and d.dif_terreno + dif_construccion + dif_predio > 0
 where p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
   and d.rol is null
 group by id_simulacion
 order by 1;

-- contribuciones (cuotas 1 y 2), global:
select count(*),
       sum(ca.cuota1) cuota1_ava,
       sum(ci.cuota1) cuota1_inf,
       sum(ca.cuota2) cuota2_ava,
       sum(ci.cuota2) cuota2_inf
  from (select max(s1.id) id from simulacion s1 where binary s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where binary s2.origen = 'I') si
  join sim_predio p
        on p.id_simulacion = sa.id
       and p.ano_vigencia_desde < 2022
       and p.tipo not in ('BC', 'PA')
  join sim_contribuciones2 ca
        on ca.id_simulacion = sa.id
       and ca.rol = p.rol
  join sim_contribuciones2 ci
        on ci.id_simulacion = si.id
       and ci.rol = p.rol;

-- contribuciones (cuotas 1 y 2), predios sin diferencias:
select count(*),
       sum(ca.cuota1) cuota1_ava,
       sum(ci.cuota1) cuota1_inf,
       sum(ca.cuota2) cuota2_ava,
       sum(ci.cuota2) cuota2_inf
  from (select max(s1.id) id from simulacion s1 where binary s1.origen = 'A') sa
 cross join 
       (select max(s2.id) id from simulacion s2 where binary s2.origen = 'I') si
  join sim_predio p
        on p.id_simulacion = sa.id
       and p.ano_vigencia_desde < 2022
       and p.tipo not in ('BC', 'PA')
  join sim_contribuciones2 ca
        on ca.id_simulacion = sa.id
       and ca.rol = p.rol
  join sim_contribuciones2 ci
        on ci.id_simulacion = si.id
       and ci.rol = p.rol
  left join diferencia d
        on d.rol = p.rol
       and d.dif_terreno + d.dif_construccion + d.dif_predio + d.dif_exencion > 0
 where d.rol is null;
 
-------------

select p.id_simulacion,
       l.tipo,
       count(*),
       sum(p.avaluo_total) avaluo
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol 
 where p.ano_vigencia_desde < 2022
 group by p.id_simulacion,
       l.tipo
 order by 1, 2;

select p.id_simulacion,
       l.tipo,
       count(*),
       sum(p.avaluo_total) avaluo
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  left join diferencia d
        on d.rol = p.rol
       and d.tipo = l.tipo
       and d.num_linea = l.num_linea 
       and d.dif_factores_terreno = 1
 where p.ano_vigencia_desde < 2022
   and d.rol is null
 group by p.id_simulacion,
       l.tipo
 order by 1, 2;

select p.id_simulacion,
       l.tipo,
       count(*),
       sum(p.avaluo_total) avaluo
  from sim_predio p
  join sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  left join diferencia d
        on d.rol = p.rol
       and d.tipo = l.tipo
       and d.num_linea = l.num_linea 
       and d.dif_factores_construccion = 1
 where p.ano_vigencia_desde < 2022
   and d.rol is null
 group by p.id_simulacion,
       l.tipo
 order by 1, 2;

select *
  from v_resumen_terreno
  into outfile 'export/resumen/rsm_terreno.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select pre.rol,
       pre.rol_actual,
       pre.tipo,
       pre.eac_base,
       lin.num_linea,
       lin.superficie,
       lin.factor_altura,
       lin.factor_comuna_ah,
       lin.cod_excepcion,
       lin.factor_excepcion,
       lin.factor_frente_fondo,
       lin.factor_guia_terreno,
       lin.factor_superficie,
       lin.factor_terreno,
       aho.cod_ah,
       aho.valor_uf,
       coalesce(aho.factor, 1) factor_ah,
       sim.factor_linea_terreno,
       sim.uf,
       sim.ipc_desde_creacion,
       0 as factor_terreno_calc,
       0 as valor_unitario_calc,
       0 as avaluo,
       lin.valor_unitario,
       c.avaluo_1,
       c.avaluo_2,
       abs(coalesce(c.avaluo_1, 0) - coalesce(c.avaluo_2, 0)) dif
  from sim_linea_comp c
  join simulacion sim
        on sim.id = c.id_simulacion_1
  join sim_predio pre
        on pre.id_simulacion = c.id_simulacion_1
       and pre.rol = c.rol
  join sim_linea lin
        on lin.id_simulacion = c.id_simulacion_1
       and lin.rol = c.rol
       and lin.tipo_terreno = 1
       and lin.num_linea = c.num_linea
  join area_homogenea aho
        on aho.id_simulacion = c.id_simulacion_1
       and aho.cod_comuna = pre.cod_comuna_actual
       and aho.cod_ah = lin.cod_ah
 where c.tipo_terreno = 1
   and c.factores_terreno_iguales = 1
   and coalesce(c.avaluo_1, 0) != coalesce(c.avaluo_2, 0)
 order by abs(coalesce(c.avaluo_1, 0) - coalesce(c.avaluo_2, 0)) desc,
       pre.rol,
       lin.num_linea
 limit 200
  into outfile 'export/resumen/dif_terreno_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_construccion
  into outfile 'export/resumen/rsm_construccion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select pre.rol,
       pre.rol_actual,
       pre.tipo,
       pre.eac_base,
       lin.num_linea,
       lin.superficie,
       lin.factor_depreciacion,
       lin.factor_guia_comercial,
       lin.factor_corrector_comercial,
       lin.factor_comunal,
       lin.factor_otros,
       lin.cod_condicion,
       lin.factor_condicion,
       cal.cod_clase,
       cal.calidad,
       cal.valor_uf,
       sim.factor_linea_construccion,
       sim.uf,
       sim.ipc_desde_creacion,
       0 as factor_construccion_calc,
       0 as valor_unitario,
       0 as avaluo,
       lin.valor_unitario,
       c.avaluo_1,
       c.avaluo_2,
       abs(coalesce(c.avaluo_1, 0) - coalesce(c.avaluo_2, 0)) dif
  from sim_linea_comp c
  join simulacion sim
        on sim.id = c.id_simulacion_1
  join sim_predio pre
        on pre.id_simulacion = c.id_simulacion_1
       and pre.rol = c.rol
  join sim_linea lin
        on lin.id_simulacion = c.id_simulacion_1
       and lin.rol = c.rol
       and lin.tipo_construccion = 1
       and lin.num_linea = c.num_linea
  join calidad cal
        on cal.id_simulacion = c.id_simulacion_1
       and cal.cod_clase = lin.cod_clase
       and cal.calidad = lin.calidad
 where c.tipo_construccion = 1
   and c.factores_construccion_iguales = 1
   and coalesce(c.avaluo_1, 0) != coalesce(c.avaluo_2, 0)
 order by abs(coalesce(c.avaluo_1, 0) - coalesce(c.avaluo_2, 0)) desc,
       pre.rol,
       lin.num_linea
 limit 200
 /* into outfile 'export/resumen/dif_construccion_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n' */;

select c.rol,
       c.num_linea,
       c.avaluo_1,
       c.avaluo_2,
       abs(c.avaluo_1 - c.avaluo_2) dif
  from sim_linea_comp c
  join 
 where c.tipo_construccion = 1
   and c.factores_construccion_iguales = 1
 order by 5 desc, 1 
 limit 200
  into outfile 'export/resumen/dif_construccion_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

-- lin.valor_unitario    = aho.valor_uf * coalesce(aho.factor, 1) * sim.factor_linea_terreno * sim.uf * sim.ipc_desde_creacion

select *
  from v_resumen_predio
  into outfile 'export/resumen/rsm_predio.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_contrib
  into outfile 'export/resumen/rsm_contribucion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_contrib_factores_iguales
  into outfile 'export/resumen/rsm_contribucion_factores_iguales.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select a.rol,
       a.cuota1,
       a.cuota2,
       i.cuota2 cuota2_inf
  from sim_contribuciones2 a
  join sim_contribuciones2 i
        on i.id_simulacion = 34
       and i.rol = a.rol
 where a.id_simulacion = 37
   and a.cuota1 > 0
   and i.cuota1 = 0
 order by a.cuota1 desc,
       a.rol
 limit 100
  into outfile 'export/resumen/contribuciones.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select dr.nombre_direccion_regional as direccion_regional,
       c.nombre_comuna comuna,
       c.cod_comuna conara,
       coalesce(p.cod_ah, ' ') ah,
       p.manzana_actual manzana,
       p.num_predio_actual predio,       
       d.cod_destino,
       d.descripcion destino,
       p.superficie,
       round(e.factor_actualizacion * p.avaluo_total_anterior) avaluo_vigente,
       p.avaluo_total avaluo_simulado,
       (p.avaluo_total - round(e.factor_actualizacion * p.avaluo_total_anterior)) / greatest(round(e.factor_actualizacion * p.avaluo_total_anterior), 1) * 100 as variacion
  from sim_predio p
  join simulacion s 
        on s.id = p.id_simulacion
  join eac 
        on eac.eac = s.eac
  join predio_eac pe 
        on pe.eac = s.eac and pe.rol = p.rol 
  join eac_base e 
        on e.eac_base = pe.eac_base
  join comuna c
        on c.cod_comuna = p.cod_comuna_actual
  join direccion_regional dr 
        on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d
        on d.cod_destino = p.cod_destino
 where p.id_simulacion = 53
   and p.avaluo_total > 0
   and p.avaluo_total >= e.factor_actualizacion * p.avaluo_total_anterior * 2
   and p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
 order by (p.avaluo_total - round(e.factor_actualizacion * p.avaluo_total_anterior)) / greatest(round(e.factor_actualizacion * p.avaluo_total_anterior), 1) desc,
       dr.nombre_direccion_regional,
       c.nombre_comuna,
       p.cod_ah,
       p.manzana_actual,
       p.num_predio_actual
  into outfile 'export/resumen/variacion_100.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';
 