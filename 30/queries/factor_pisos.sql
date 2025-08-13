select p.piso_desde,
       p.piso_hasta,
       c1.factor as f1,
       c2.factor as f2,
       c3.factor as f3,
       c4.factor as f4,
       c5.factor as f5
  from (
select distinct
       piso_desde,
       piso_hasta
  from av30_param_construccion.factor_pisos
 where id_param = 27768) p
  left join (
select piso_desde,
       piso_hasta,
       factor
  from av30_param_construccion.factor_pisos
 where id_param = 27768
   and calidad = 1) c1 on c1.piso_desde = p.piso_desde
  left join (
select piso_desde,
       piso_hasta,
       factor
  from av30_param_construccion.factor_pisos
 where id_param = 27768
   and calidad = 2) c2 on c2.piso_desde = p.piso_desde
   left join (
select piso_desde,
       piso_hasta,
       factor
  from av30_param_construccion.factor_pisos
 where id_param = 27768
   and calidad = 3) c3 on c3.piso_desde = p.piso_desde
  left join (
select piso_desde,
       piso_hasta,
       factor
  from av30_param_construccion.factor_pisos
 where id_param = 27768
   and calidad = 4) c4 on c4.piso_desde = p.piso_desde
  left join (
select piso_desde,
       piso_hasta,
       factor
  from av30_param_construccion.factor_pisos
 where id_param = 27768
   and calidad = 5) c5 on c5.piso_desde = p.piso_desde
 order by 1, 2;

