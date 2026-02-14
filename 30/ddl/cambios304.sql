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

-- 30/01/2026

select p.rol,
       case p.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           when 'PA' then 'hijo'
           when 'BC' then 'bien comun'
           else p.tipo
       end as tipo,
       p.piso_maximo,
       pm.piso_maximo
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = c.id 
       and pm.rol = p.rol
 where c.id = 26
   and coalesce(p.piso_maximo, 0) <> coalesce(pm.piso_maximo, 0)
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/dif_piso_maximo.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 14/02/2026

-- TODO: completar con otros coeficientes, integrar en proceso
insert into av30_simulacion.uso_coeficientes (
       id_proceso,
       frente_fondo,
       superficie
) values (
       27644,
       avaluo30.coeficiente_a_evaluar(27644, 'FREFO', '1'),
       coalesce(
           avaluo30.coeficiente_a_evaluar(27644, 'SUPER', 'tramos'),
           avaluo30.coeficiente_a_evaluar(27644, 'SUPER', 'funcion'))
);
