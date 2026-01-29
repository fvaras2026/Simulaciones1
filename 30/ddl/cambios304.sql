-- 28/01/2026:

insert into av30_proceso.param_compuesto(nombre, fecha_creacion, eac, activo)
values ('exencion', now(), '14', 1);

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 584 id_param,
       'P' tipo,
       codigo,
       nombre,
       coalesce(factor_bak, factor),
       exencion_dfl2
  from av30_general.exencion;

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 584 id_param,
       'L' tipo,
       codigo,
       nombre,
       factor,
       0 exencion_dfl2
  from av30_general.exencion_lineas;

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 589 id_param,
       'P' tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
  from av30_general.exencion;

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 589 id_param,
       'L' tipo,
       codigo,
       nombre,
       factor,
       0 exencion_dfl2
  from av30_general.exencion_lineas;
