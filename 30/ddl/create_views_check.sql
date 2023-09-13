use avaluo30;

-- comparacion ultimas simulaciones av20 y av30, para chequear consistencia
drop view if exists avaluo30.v_check_23 cascade;
drop view if exists avaluo30.v_check_sim0 cascade;
drop view if exists avaluo30.v_check_sim0_construccion cascade;
drop view if exists avaluo30.v_check_sim0_suelo cascade;

create view avaluo30.v_check_23 as
select a2.id idp2,
       a31.id idp3,
       a2.cnt cnt2,
       a31.cnt cnt31,
       a32.cnt cnt32,
       a2.a a2,
       a31.a a3,
       a2.e e2,
       a31.e e3,
       a2.c1 c21,
       a31.c1 c31,
       a2.c2 c22,
       a32.c2 c32,
       case when a2.cnt = a31.cnt and a2.cnt = a32.cnt then 'ok' else 'dif' end c_cnt,
       case when a2.a = a31.a then 'ok' else 'dif' end a,
       case when a2.e = a31.e then 'ok' else 'dif' end e,
       case when a2.c1 = a31.c1 then 'ok' else 'dif' end c_c1,
       case when a2.c2 = a32.c2 then 'ok' else 'dif' end c_c2
  from (
select s.id, count(*) cnt, sum(p.avaluo_total) a, sum(p.avaluo_exento) e, sum(c.cuota1) c1, sum(c.cuota2) c2
  from avaluo20.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
 group by s.id) a2
 cross join (
select s.id, count(*) cnt, sum(a.avaluo) a, sum(e.avaluo_exento) e, sum(c.total) c1
  from avaluo30.v_ultima_simulacion s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.rol = a.rol
       and c.cuota = 1
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id
	   and e.rol = a.rol
 group by s.id) a31
 cross join (
select count(*) cnt, sum(c.total) c2
  from avaluo30.v_ultima_simulacion s
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = s.id
       and c.cuota = 2) a32;

create view avaluo30.v_check_sim0_construccion as
select round(a.avaluo / l.avaluo, 5) d,
       -- l.cod_condicion,
       count(*)
  from avaluo30.v_ultima_simulacion s
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
	   and a.tipo_construccion = 1
  join av30_simulacion.linea_construccion c
        on c.id_proceso = s.id 
	   and c.rol = a.rol
       and c.num_linea = a.num_linea
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = a.rol
       and l.tipo = a.tipo
       and l.num_linea = a.num_linea
 group by 1 -- , 2
 -- order by 3 desc;
 order by 2 desc;

create view avaluo30.v_check_sim0_suelo as
select round(a.avaluo / l.avaluo, 4) d,
       count(*)
  from avaluo30.v_ultima_simulacion s
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id 
	   and a.tipo_suelo = 1
  join av30_simulacion.linea_terreno c
        on c.id_proceso = s.id 
	   and c.rol = a.rol
       and c.num_linea = a.num_linea
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = a.rol
       and l.tipo = a.tipo
       and l.num_linea = a.num_linea
 group by 1
 order by 2 desc;

-- revisiones en simulacion 0:
-- en terreno, solo una diferencia, producto de diferencia en lineas
select p.rol,
       p.avaluo_terreno,
       a.avaluo_terreno
   from av30_proceso.proceso s
   join av30_catastro.predio p
         on p.id_proceso = s.id_catastro
   join av30_simulacion.predio_avaluo a 
         on a.id_proceso = s.id 
        and a.rol = p.rol 
  where s.id = 21
    and a.avaluo_terreno <> p.avaluo_terreno;
-- en construccion, 3 casos con diferencias grandes, producto de diferencia en lineas,
-- y casos con diferencias de $9, $12, $19, $22, producto de error de calculo en informatica
select a.avaluo_construccion - p.avaluo_construccion dif,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
         on p.id_proceso = s.id_catastro
  join av30_simulacion.predio_avaluo a 
         on a.id_proceso = s.id 
        and a.rol = p.rol 
 where s.id = 21
 group by 1
 order by 1;
