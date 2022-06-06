use avaluo;

/* drop views */

drop view if exists v_simulacion0 cascade;

/* create views */

create view v_simulacion0 as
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
