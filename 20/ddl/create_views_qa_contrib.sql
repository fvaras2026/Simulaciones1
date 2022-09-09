use qa;

/* drop views */

drop view if exists qa.v_rangos_contrib cascade;

create view v_rangos_contrib as
select r.desde,
       r.hasta,
       count(*) 
  from avaluo20.contribucion c
  join avaluo20.contribucion c0 
        on c0.id_proceso = 316
       and c0.rol = c.rol 
  join qa.rango r
        on (r.desde is null or r.desde <= c.cuota1 - c0.cuota1)
       and (r.hasta is null or c.cuota1 - c0.cuota1 < r.hasta)
 where c.id_proceso = 336
 group by r.desde,
       r.hasta
 order by r.desde;